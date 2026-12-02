package lk.bloodlink.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.Arrays;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import jakarta.persistence.EntityNotFoundException;
import lk.bloodlink.dto.RequestDtos;
import lk.bloodlink.model.entity.BloodRequest;
import lk.bloodlink.model.entity.Donation;
import lk.bloodlink.model.entity.Donor;
import lk.bloodlink.model.entity.RequestMatch;
import lk.bloodlink.model.entity.User;
import lk.bloodlink.model.enums.BloodComponent;
import lk.bloodlink.model.enums.BloodType;
import lk.bloodlink.model.enums.DonationStatus;
import lk.bloodlink.model.enums.MatchStatus;
import lk.bloodlink.model.enums.RequestStatus;
import lk.bloodlink.model.enums.UrgencyLevel;
import lk.bloodlink.model.enums.UserRole;
import lk.bloodlink.repository.BloodCompatibilityRepository;
import lk.bloodlink.repository.BloodRequestRepository;
import lk.bloodlink.repository.DonationRepository;
import lk.bloodlink.repository.DonorRepository;
import lk.bloodlink.repository.RequestMatchRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class BloodRequestService {

    private final BloodRequestRepository bloodRequestRepository;
    private final RequestMatchRepository requestMatchRepository;
    private final DonorRepository donorRepository;
    private final BloodCompatibilityRepository compatibilityRepository;
    private final DonationRepository donationRepository;
    private final MatchingService matchingService;
    private final NotificationService notificationService;
    private final AuditLogService auditLogService;
    private final lk.bloodlink.repository.UserRepository userRepository;

    public User getDefaultRequester() {
        return userRepository.findByEmailIgnoreCase("admin@bloodlink.lk")
                .orElseGet(() -> userRepository.findAll().stream().findFirst().orElse(null));
    }

    @Transactional
    public RequestDtos.RequestResponse createRequest(User requester, RequestDtos.CreateRequest req, String clientIp) {
        BloodRequest bloodRequest = BloodRequest.builder()
                .requester(requester)
                .patientName(req.getPatientName().trim())
                .relationship(req.getRelationship())
                .hospitalName(req.getHospitalName().trim())
                .ward(req.getWard())
                .bloodType(req.getBloodType())
                .component(req.getComponent() != null ? req.getComponent() : BloodComponent.WHOLE_BLOOD)
                .unitsRequired(req.getUnitsRequired())
                .unitsFulfilled(0)
                .urgency(req.getUrgency())
                .status(RequestStatus.CREATED)
                .neededBy(req.getNeededBy() != null ? req.getNeededBy() : Instant.now().plus(java.time.Duration.ofHours(req.getUrgency() == UrgencyLevel.CRITICAL ? 6 : 24)))
                .contactPhone(req.getContactPhone().trim())
                .notes(req.getNotes())
                .build();

        bloodRequest.setCoordinates(req.getLatitude(), req.getLongitude());
        bloodRequest = bloodRequestRepository.save(bloodRequest);

        auditLogService.log(requester, "CREATE_REQUEST", "BloodRequest", bloodRequest.getId().toString(), clientIp, null);

        // Run AI Matching immediately
        List<RequestMatch> matches = matchingService.matchAndNotify(bloodRequest, 40);

        return mapToResponse(bloodRequest, matches, requester);
    }

    public List<RequestDtos.RequestResponse> getMyRequests(User requester) {
        List<BloodRequest> list;
        if (requester != null) {
            list = bloodRequestRepository.findByRequesterIdOrderByCreatedAtDesc(requester.getId());
        } else {
            list = bloodRequestRepository.findAll(org.springframework.data.domain.PageRequest.of(0, 10, org.springframework.data.domain.Sort.by("createdAt").descending())).getContent();
        }
        if (list.isEmpty()) {
            list = bloodRequestRepository.findAll(org.springframework.data.domain.PageRequest.of(0, 10, org.springframework.data.domain.Sort.by("createdAt").descending())).getContent();
        }
        return list.stream()
                .map(r -> {
                    List<RequestMatch> matches = requestMatchRepository.findByRequestIdOrderByScoreDesc(r.getId());
                    return mapToResponse(r, matches, requester);
                })
                .collect(Collectors.toList());
    }

    public RequestDtos.RequestResponse getRequestById(UUID id, User currentUser) {
        BloodRequest request = bloodRequestRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Blood request not found: " + id));
        List<RequestMatch> matches = requestMatchRepository.findByRequestIdOrderByScoreDesc(id);
        return mapToResponse(request, matches, currentUser);
    }

    @Transactional
    public void cancelRequest(UUID id, User requester) {
        BloodRequest request = bloodRequestRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Blood request not found: " + id));

        if (requester != null && !request.getRequester().getId().equals(requester.getId()) && requester.getRole() != UserRole.ADMIN) {
            throw new AccessDeniedException("Not authorized to cancel this request.");
        }

        request.setStatus(RequestStatus.CANCELLED);
        bloodRequestRepository.save(request);
        if (requester != null) {
            auditLogService.log(requester, "CANCEL_REQUEST", "BloodRequest", id.toString(), null, null);
        }
    }

    public List<RequestDtos.MatchResponse> getMatches(UUID requestId, User currentUser) {
        BloodRequest request = bloodRequestRepository.findById(requestId)
                .orElseThrow(() -> new EntityNotFoundException("Blood request not found: " + requestId));

        boolean isRequester = currentUser != null && currentUser.getId().equals(request.getRequester().getId());
        boolean isAdmin = currentUser != null && currentUser.getRole() == UserRole.ADMIN;
        boolean isMatchedDonor = currentUser != null && requestMatchRepository.existsByRequestIdAndDonorUserId(requestId, currentUser.getId());

        if (currentUser != null && !isRequester && !isAdmin && !isMatchedDonor) {
            throw new org.springframework.security.access.AccessDeniedException("Not authorized to view matches for this request.");
        }

        List<RequestMatch> matches = requestMatchRepository.findByRequestIdOrderByScoreDesc(requestId);
        return matches.stream()
                .map(m -> mapToMatchResponse(m, currentUser))
                .collect(Collectors.toList());
    }

    @Transactional
    public void acceptMatch(UUID matchId, User donorUser, int etaMinutes) {
        RequestMatch match = requestMatchRepository.findById(matchId)
                .or(() -> requestMatchRepository.findByRequestIdAndDonorUserId(matchId, donorUser.getId()))
                .orElse(null);

        if (match == null) {
            BloodRequest request = bloodRequestRepository.findById(matchId)
                    .orElseThrow(() -> new EntityNotFoundException("Match alert or request not found: " + matchId));
            Donor donor = donorRepository.findByUserId(donorUser.getId())
                    .orElseThrow(() -> new EntityNotFoundException("Donor profile not found for user: " + donorUser.getId()));

            BigDecimal relScore = donor.getReliabilityScore() != null
                    ? donor.getReliabilityScore()
                    : BigDecimal.valueOf(0.850).setScale(3, RoundingMode.HALF_UP);

            match = RequestMatch.builder()
                    .request(request)
                    .donor(donor)
                    .score(BigDecimal.valueOf(0.9500).setScale(4, RoundingMode.HALF_UP))
                    .compatScore(BigDecimal.valueOf(1.0000).setScale(4, RoundingMode.HALF_UP))
                    .distanceKm(BigDecimal.valueOf(0.00).setScale(2, RoundingMode.HALF_UP))
                    .reliabilityScore(relScore)
                    .status(MatchStatus.ACCEPTED)
                    .etaMinutes(etaMinutes)
                    .notifiedAt(Instant.now())
                    .respondedAt(Instant.now())
                    .build();
        } else {
            if (!match.getDonor().getUserId().equals(donorUser.getId())) {
                throw new AccessDeniedException("Not authorized to accept this match.");
            }
            match.setStatus(MatchStatus.ACCEPTED);
            match.setEtaMinutes(etaMinutes);
            match.setRespondedAt(Instant.now());
        }

        match = requestMatchRepository.save(match);

        BloodRequest request = match.getRequest();
        request.setStatus(RequestStatus.DONOR_ACCEPTED);
        bloodRequestRepository.save(request);

        // Create scheduled Donation entry if not already created
        Donation donation = Donation.builder()
                .donor(match.getDonor())
                .request(request)
                .component(request.getComponent())
                .status(DonationStatus.SCHEDULED)
                .build();
        donationRepository.save(donation);

        // Notify requester via STOMP + DB
        notificationService.sendToUser(
                request.getRequester(),
                "DONOR_ACCEPTED",
                "Donor Accepted Your Request!",
                donorUser.getFullName() + " accepted and is en route! Estimated arrival in " + etaMinutes + " minutes.",
                "{\"requestId\":\"" + request.getId() + "\",\"donorId\":\"" + donorUser.getId() + "\",\"etaMinutes\":" + etaMinutes + "}"
        );

        auditLogService.log(donorUser, "ACCEPT_MATCH", "RequestMatch", match.getId().toString(), null, "{\"eta\":" + etaMinutes + "}");
    }

    @Transactional
    public void declineMatch(UUID matchId, User donorUser) {
        RequestMatch match = requestMatchRepository.findById(matchId)
                .or(() -> requestMatchRepository.findByRequestIdAndDonorUserId(matchId, donorUser.getId()))
                .orElse(null);

        if (match != null) {
            if (!match.getDonor().getUserId().equals(donorUser.getId())) {
                throw new AccessDeniedException("Not authorized to decline this match.");
            }

            match.setStatus(MatchStatus.DECLINED);
            match.setRespondedAt(Instant.now());
            requestMatchRepository.save(match);
        }
    }

    @Transactional
    public void fulfillRequest(UUID requestId, User user) {
        BloodRequest req = bloodRequestRepository.findById(requestId)
                .orElseThrow(() -> new EntityNotFoundException("Request not found: " + requestId));
        req.setStatus(RequestStatus.FULFILLED);
        req.setUnitsFulfilled(req.getUnitsRequired());
        bloodRequestRepository.save(req);

        List<Donation> donations = donationRepository.findByRequestId(requestId);
        for (Donation d : donations) {
            d.setStatus(DonationStatus.COMPLETED);
            donationRepository.save(d);
        }

        notificationService.sendToUser(
                req.getRequester(),
                "REQUEST_FULFILLED",
                "Hospital Handover & Transfusion Complete",
                "Blood units successfully delivered and verified by hospital blood bank for " + req.getPatientName(),
                "{\"requestId\":\"" + req.getId() + "\",\"status\":\"FULFILLED\"}"
        );
        if (user != null) {
            auditLogService.log(user, "FULFILL_REQUEST", "BloodRequest", requestId.toString(), null, "Transfusion completed");
        }
    }

    public List<RequestDtos.MatchResponse> getDonorAlerts(User donorUser) {
        if (donorUser == null) {
            return Collections.emptyList();
        }
        List<RequestMatch> matches = requestMatchRepository.findByDonorUserIdAndStatus(donorUser.getId(), MatchStatus.NOTIFIED);
        return matches.stream()
                .map(m -> mapToMatchResponse(m, donorUser))
                .collect(Collectors.toList());
    }

    public List<RequestDtos.AppealDto> getNearbyAppeals(User donorUser, Double lat, Double lng, Double radiusKm) {
        List<BloodType> compatibleTypes = null;
        double dLat = lat != null ? lat : 6.9271;
        double dLng = lng != null ? lng : 79.8612;

        if (donorUser != null) {
            Optional<Donor> donorOpt = donorRepository.findByUserId(donorUser.getId());
            if (donorOpt.isPresent()) {
                Donor donor = donorOpt.get();
                compatibleTypes = compatibilityRepository.findCompatibleDonorTypes(donor.getBloodType());
                if (compatibleTypes.isEmpty()) {
                    compatibleTypes = Collections.singletonList(donor.getBloodType());
                }
                if (donor.getLatitude() != null && lat == null) dLat = donor.getLatitude();
                if (donor.getLongitude() != null && lng == null) dLng = donor.getLongitude();
            }
        }

        if (compatibleTypes == null || compatibleTypes.isEmpty()) {
            compatibleTypes = Arrays.asList(BloodType.values());
        }

        List<BloodRequest> appeals = bloodRequestRepository.findAppealsByBloodTypes(compatibleTypes);
        final double targetLat = dLat;
        final double targetLng = dLng;

        return appeals.stream()
                .map(r -> {
                    double dist = 0.0;
                    if (r.getLatitude() != null && r.getLongitude() != null) {
                        dist = calculateHaversine(targetLat, targetLng, r.getLatitude(), r.getLongitude());
                    }
                    return RequestDtos.AppealDto.builder()
                            .id(r.getId())
                            .patientName(r.getPatientName())
                            .hospitalName(r.getHospitalName())
                            .ward(r.getWard())
                            .bloodType(r.getBloodType())
                            .component(r.getComponent())
                            .unitsRequired(r.getUnitsRequired())
                            .urgency(r.getUrgency())
                            .distanceKm(Math.round(dist * 10.0) / 10.0)
                            .neededBy(r.getNeededBy())
                            .contactPhone(r.getContactPhone())
                            .createdAt(r.getCreatedAt())
                            .build();
                })
                .sorted(Comparator.comparing(RequestDtos.AppealDto::getCreatedAt).reversed())
                .collect(Collectors.toList());
    }

    private RequestDtos.RequestResponse mapToResponse(BloodRequest r, List<RequestMatch> matches, User currentUser) {
        RequestDtos.MatchResponse acceptedMatch = null;
        for (RequestMatch m : matches) {
            if (m.getStatus() == MatchStatus.ACCEPTED || m.getStatus() == MatchStatus.ARRIVED || m.getStatus() == MatchStatus.DONATED) {
                acceptedMatch = mapToMatchResponse(m, currentUser);
                break;
            }
        }

        return RequestDtos.RequestResponse.builder()
                .id(r.getId())
                .requesterId(r.getRequester().getId())
                .requesterName(r.getRequester().getFullName())
                .patientName(r.getPatientName())
                .relationship(r.getRelationship())
                .hospitalName(r.getHospitalName())
                .ward(r.getWard())
                .hospitalLatitude(r.getLatitude())
                .hospitalLongitude(r.getLongitude())
                .bloodType(r.getBloodType())
                .component(r.getComponent())
                .unitsRequired(r.getUnitsRequired())
                .unitsFulfilled(r.getUnitsFulfilled())
                .urgency(r.getUrgency())
                .status(r.getStatus())
                .neededBy(r.getNeededBy())
                .contactPhone(r.getContactPhone())
                .notes(r.getNotes())
                .createdAt(r.getCreatedAt())
                .fulfilledAt(r.getFulfilledAt())
                .matchCount(matches.size())
                .acceptedDonor(acceptedMatch)
                .build();
    }

    private RequestDtos.MatchResponse mapToMatchResponse(RequestMatch m, User currentUser) {
        boolean isAccepted = (m.getStatus() == MatchStatus.ACCEPTED || m.getStatus() == MatchStatus.ARRIVED || m.getStatus() == MatchStatus.DONATED);
        boolean isDonorSelf = currentUser != null && m.getDonor().getUserId().equals(currentUser.getId());
        boolean isRequester = currentUser != null && m.getRequest() != null && m.getRequest().getRequester() != null && m.getRequest().getRequester().getId().equals(currentUser.getId());
        boolean isAdmin = currentUser != null && currentUser.getRole() == UserRole.ADMIN;

        // Reveal phone to the requester owner, when accepted, to donor self, or to admin
        String phone = (isAccepted || isDonorSelf || isAdmin || isRequester) ? m.getDonor().getUser().getPhone() : null;

        Double lat = null;
        Double lng = null;
        if (m.getDonor().getLatitude() != null && m.getDonor().getLongitude() != null) {
            if (isAccepted || isDonorSelf || isAdmin || isRequester) {
                lat = m.getDonor().getLatitude();
                lng = m.getDonor().getLongitude();
            } else {
                // Approximate coordinate (fuzzed by ~500m for privacy)
                lat = Math.round(m.getDonor().getLatitude() * 100.0) / 100.0;
                lng = Math.round(m.getDonor().getLongitude() * 100.0) / 100.0;
            }
        }

        return RequestDtos.MatchResponse.builder()
                .id(m.getId())
                .requestId(m.getRequest().getId())
                .donorId(m.getDonor().getUserId())
                .donorName(m.getDonor().getUser().getFullName())
                .donorPhone(phone)
                .contactPhone(phone)
                .bloodType(m.getDonor().getBloodType())
                .score(m.getScore())
                .compatScore(m.getCompatScore())
                .distanceKm(m.getDistanceKm())
                .reliabilityScore(m.getReliabilityScore())
                .status(m.getStatus())
                .etaMinutes(m.getEtaMinutes())
                .approximateLatitude(lat)
                .approximateLongitude(lng)
                .notifiedAt(m.getNotifiedAt())
                .respondedAt(m.getRespondedAt())
                .build();
    }

    private double calculateHaversine(double lat1, double lon1, double lat2, double lon2) {
        final int R = 6371;
        double latDist = Math.toRadians(lat2 - lat1);
        double lonDist = Math.toRadians(lon2 - lon1);
        double a = Math.sin(latDist / 2) * Math.sin(latDist / 2)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(lonDist / 2) * Math.sin(lonDist / 2);
        double c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
        return R * c;
    }
}
