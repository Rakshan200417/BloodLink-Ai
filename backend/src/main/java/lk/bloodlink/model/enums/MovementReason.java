package lk.bloodlink.model.enums;

import com.fasterxml.jackson.annotation.JsonCreator;

public enum MovementReason {
    DONATION,
    TRANSFUSION,
    EXPIRY,
    TRANSFER_IN,
    TRANSFER_OUT,
    ADJUSTMENT;

    @JsonCreator
    public static MovementReason fromString(String value) {
        if (value == null) return null;
        String v = value.trim().toUpperCase();
        return switch (v) {
            case "ROUTINE_DONATION", "DONATION" -> DONATION;
            case "EMERGENCY_DISPATCH", "TRANSFUSION" -> TRANSFUSION;
            case "EXPIRED_DISPOSAL", "EXPIRY" -> EXPIRY;
            case "QA_QUARANTINE", "ADJUSTMENT" -> ADJUSTMENT;
            case "TRANSFER_IN" -> TRANSFER_IN;
            case "TRANSFER_OUT" -> TRANSFER_OUT;
            default -> {
                try {
                    yield MovementReason.valueOf(v);
                } catch (Exception e) {
                    yield ADJUSTMENT;
                }
            }
        };
    }
}

