package com.mednet.auth.security;

import java.util.List;
import java.util.Set;

public final class AccountWorkspaceRoles {

    private static final Set<String> PATIENT_CAPABLE_ACCOUNT_TYPES = Set.of("PATIENT", "PROVIDER");

    private AccountWorkspaceRoles() {
    }

    public static List<String> available(String accountType, boolean approvedProvider) {
        if (accountType != null && PATIENT_CAPABLE_ACCOUNT_TYPES.contains(accountType)) {
            return approvedProvider ? List.of("PATIENT", "PROVIDER") : List.of("PATIENT");
        }
        return accountType == null || accountType.isBlank() ? List.of() : List.of(accountType);
    }

    public static String defaultRole(String accountType, boolean approvedProvider) {
        if (accountType != null && PATIENT_CAPABLE_ACCOUNT_TYPES.contains(accountType)) {
            return approvedProvider ? "PROVIDER" : "PATIENT";
        }
        return accountType;
    }
}
