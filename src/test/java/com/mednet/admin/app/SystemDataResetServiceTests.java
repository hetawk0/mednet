package com.mednet.admin.app;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class SystemDataResetServiceTests {

    @Test
    void resetIsAllowedOnlyForDevOrTestAndNeverWithAProductionProfile() {
        assertThat(SystemDataResetService.hasAllowedProfile(new String[] {"dev"})).isTrue();
        assertThat(SystemDataResetService.hasAllowedProfile(new String[] {"test"})).isTrue();
        assertThat(SystemDataResetService.hasAllowedProfile(new String[] {"dev", "prod"})).isFalse();
        assertThat(SystemDataResetService.hasAllowedProfile(new String[] {"production"})).isFalse();
        assertThat(SystemDataResetService.hasAllowedProfile(new String[] {})).isFalse();
    }

    @Test
    void resetAcceptsOnlyLocalDevelopmentOrExplicitlyNamedTestDatabases() {
        assertThat(SystemDataResetService.hasSafeDatabaseTarget("jdbc:h2:mem:mednet-reset")).isTrue();
        assertThat(SystemDataResetService.hasSafeDatabaseTarget("jdbc:postgresql://localhost:5432/mednet")).isTrue();
        assertThat(SystemDataResetService.hasSafeDatabaseTarget("jdbc:postgresql://127.0.0.1/mednet_dev")).isTrue();
        assertThat(SystemDataResetService.hasSafeDatabaseTarget("jdbc:postgresql://qa.example.test/mednet_test")).isTrue();
        assertThat(SystemDataResetService.hasSafeDatabaseTarget("jdbc:postgresql://prod.example.com/mednet")).isFalse();
        assertThat(SystemDataResetService.hasSafeDatabaseTarget("jdbc:postgresql://localhost/mednet_prod")).isFalse();
        assertThat(SystemDataResetService.hasSafeDatabaseTarget("")).isFalse();
    }
}
