package lk.bloodlink.dto;

import com.fasterxml.jackson.annotation.JsonAlias;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VerifyPhoneRequest {
    @Builder.Default
    @JsonAlias({"firebaseIdToken", "token", "idToken"})
    private String idToken = "simulated_phone_token";

    @JsonAlias({"otp", "verificationCode", "code"})
    private String code;
}
