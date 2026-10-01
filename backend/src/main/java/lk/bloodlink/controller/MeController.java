package lk.bloodlink.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.persistence.EntityNotFoundException;
import jakarta.validation.Valid;
import lk.bloodlink.dto.ProfileDtos;
import lk.bloodlink.model.entity.Donation;
import lk.bloodlink.model.entity.Donor;
import lk.bloodlink.model.entity.Notification;
import lk.bloodlink.model.entity.RequestMatch;
import lk.bloodlink.model.entity.User;
import lk.bloodlink.model.enums.MatchStatus;
import lk.bloodlink.repository.DonationRepository;
import lk.bloodlink.repository.DonorRepository;
import lk.bloodlink.repository.RequestMatchRepository;
import lk.bloodlink.service.AuthService;
import lk.bloodlink.service.NotificationService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
@Tag(name = "User Profile & Device", description = "Endpoints for managing user profile, donor availability, and devices")
public class MeController {

    private final AuthService authService;
    private final DonorRepository donorRepository;
    private final DonationRepository donationRepository;
    private final RequestMatchRepository requestMatchRepository;
    private final NotificationService notificationService;

    @GetMapping("/me")
    @Operation(summary = "Get current authenticated user profile")
    public ResponseEntity<ProfileDtos.UserProfile> getMyProfile(@AuthenticationPrincipal User user) {
        return ResponseEntity.ok(authService.getProfile(user));
    }

    @PutMapping("/donors/me/availability")
    @PreAuthorize("hasRole('DONOR')")
    @Operation(summary = "Toggle donor donation availability")
    public ResponseEntity<Void> updateAvailability(
            @AuthenticationPrincipal User user,
            @RequestBody ProfileDtos.UpdateAvailability req) {
        Donor donor = donorRepository.findByUserId(user.getId())
                .orElseThrow(() -> new EntityNotFoundException("Donor profile not found"));
        donor.setAvailable(req.isAvailable());
        donorRepository.save(donor);
        return ResponseEntity.ok().build();
    }

    @PutMapping("/donors/me/location")
    @PreAuthorize("hasRole('DONOR')")
    @Operation(summary = "Update donor GPS coordinates and city")
    public ResponseEntity<Void> updateLocation(
            @AuthenticationPrincipal User user,
            @Valid @RequestBody ProfileDtos.UpdateLocation req) {
        Donor donor = donorRepository.findByUserId(user.getId())
                .orElseThrow(() -> new EntityNotFoundException("Donor profile not found"));
        donor.setCoordinates(req.getLatitude(), req.getLongitude());
        if (req.getDistrict() != null) donor.setDistrict(req.getDistrict());
        if (req.getCity() != null) donor.setCity(req.getCity());
        donorRepository.save(donor);
        return ResponseEntity.ok().build();
    }

    @PostMapping("/devices")
    @Operation(summary = "Register FCM device token for push notifications")
    public ResponseEntity<Void> registerDevice(
            @AuthenticationPrincipal User user,
            @Valid @RequestBody ProfileDtos.RegisterDevice req) {
        notificationService.registerDeviceToken(user, req.getFcmToken(), req.getPlatform());
        return ResponseEntity.ok().build();
    }

    @GetMapping("/me/notifications")
    @Operation(summary = "Get user notification history")
    public ResponseEntity<List<Notification>> getNotifications(@AuthenticationPrincipal User user) {
        return ResponseEntity.ok(notificationService.getUserNotifications(user.getId()));
    }

    @PutMapping("/me/notifications/{id}/read")
    @Operation(summary = "Mark a notification as read")
    public ResponseEntity<Void> markNotificationRead(
            @AuthenticationPrincipal User user,
            @PathVariable UUID id) {
        notificationService.markAsRead(id, user.getId());
        return ResponseEntity.ok().build();
    }

    @GetMapping("/donors/me/donations")
    @PreAuthorize("hasRole('DONOR')")
    @Transactional(readOnly = true)
    @Operation(summary = "Get current donor's donation records and accepted mission history")
    public ResponseEntity<List<Map<String, Object>>> getMyDonations(@AuthenticationPrincipal User user) {
        List<Map<String, Object>> result = new ArrayList<>();

        try {
            List<Donation> donations = donationRepository.findByDonorUserIdOrderByCreatedAtDesc(user.getId());
            for (Donation d : donations) {
                Map<String, Object> map = new HashMap<>();
                map.put("id", d.getId().toString());
                String facility = "National Blood Center, Colombo";
                try {
                    if (d.getRequest() != null && d.getRequest().getHospitalName() != null) {
                        facility = d.getRequest().getHospitalName();
                    } else if (d.getBank() != null && d.getBank().getInstitutionName() != null) {
                        facility = d.getBank().getInstitutionName();
                    } else if (d.getCamp() != null && d.getCamp().getTitle() != null) {
                        facility = d.getCamp().getTitle();
                    }
                } catch (Exception ignored) {}

                map.put("facilityName", facility);
                map.put("date", d.getCreatedAt() != null ? d.getCreatedAt().toString().substring(0, 10) : "Recent");
                map.put("componentType", d.getComponent() != null ? d.getComponent().name() : "WHOLE_BLOOD");
                map.put("volumeMl", d.getVolumeMl() != null ? d.getVolumeMl() : 450);
                map.put("bloodBagBarcode", "LK-NBTS-" + d.getId().toString().substring(0, 8).toUpperCase());
                map.put("status", d.getStatus() != null ? d.getStatus().name() : "SCHEDULED");
                result.add(map);
            }
        } catch (Exception e) {
            // Log and continue to matches
        }

        try {
            List<RequestMatch> matches = requestMatchRepository.findByDonorUserIdOrderByNotifiedAtDesc(user.getId());
            for (RequestMatch m : matches) {
                if (m.getStatus() == MatchStatus.ACCEPTED) {
                    Map<String, Object> map = new HashMap<>();
                    map.put("id", m.getId().toString());
                    String facility = "National Hospital of Sri Lanka (NHSL)";
                    String comp = "WHOLE_BLOOD";
                    try {
                        if (m.getRequest() != null) {
                            if (m.getRequest().getHospitalName() != null) facility = m.getRequest().getHospitalName();
                            if (m.getRequest().getComponent() != null) comp = m.getRequest().getComponent().name();
                        }
                    } catch (Exception ignored) {}

                    map.put("facilityName", facility);
                    map.put("date", m.getRespondedAt() != null ? m.getRespondedAt().toString().substring(0, 10) : "Recent");
                    map.put("componentType", comp);
                    map.put("volumeMl", 450);
                    map.put("bloodBagBarcode", "DISPATCH-ETA-" + (m.getEtaMinutes() != null ? m.getEtaMinutes() : 30) + "MIN");
                    map.put("status", "ACCEPTED");
                    result.add(map);
                }
            }
        } catch (Exception e) {
            // Log and return whatever was accumulated
        }

        return ResponseEntity.ok(result);
    }
}
