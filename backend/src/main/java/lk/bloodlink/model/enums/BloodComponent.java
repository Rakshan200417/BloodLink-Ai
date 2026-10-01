package lk.bloodlink.model.enums;

import com.fasterxml.jackson.annotation.JsonCreator;

public enum BloodComponent {
    WHOLE_BLOOD,
    PLATELETS,
    PLASMA,
    RED_CELLS,
    PRBC,
    FFP,
    CRYOPRECIPITATE;

    @JsonCreator
    public static BloodComponent fromString(String value) {
        if (value == null) return WHOLE_BLOOD;
        String v = value.trim().toUpperCase();
        return switch (v) {
            case "PRBC", "PACKED_RED_CELLS", "RED_CELLS" -> RED_CELLS;
            case "FFP", "FRESH_FROZEN_PLASMA", "PLASMA" -> PLASMA;
            case "PLATELETS", "RDP", "PLATELET_CONCENTRATE" -> PLATELETS;
            case "CRYOPRECIPITATE" -> CRYOPRECIPITATE;
            default -> {
                try {
                    yield BloodComponent.valueOf(v);
                } catch (Exception e) {
                    yield WHOLE_BLOOD;
                }
            }
        };
    }
}

