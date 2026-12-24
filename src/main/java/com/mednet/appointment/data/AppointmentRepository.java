package com.mednet.appointment.data;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import jakarta.persistence.LockModeType;
import com.mednet.provider.data.ProviderAvailabilitySlotEntity;

public interface AppointmentRepository extends JpaRepository<AppointmentEntity, String> {
    // The appointment list views. They are filtered and ordered here so that pages and counts
    // cover every appointment, not only the rows of one page.
    String VIEW_FROM = """
            select appointment from AppointmentEntity appointment,
                 ProviderAvailabilitySlotEntity slot,
                 PlatformAccountEntity patient
            where slot.id = appointment.availabilitySlotId
              and patient.id = appointment.patientAccountId
            """;
    String FOR_PATIENT = " and appointment.patientAccountId = :ownerId";
    String FOR_PROVIDER = " and appointment.providerApplicationId = :ownerId";
    /** A new request, or a new time the patient asked for. */
    String NEEDS_RESPONSE = """
             (appointment.status = 'PENDING'
                or (appointment.status = 'RESCHEDULE_REQUESTED'
                    and appointment.rescheduleRequestedByEmail is not null
                    and lower(appointment.rescheduleRequestedByEmail) = lower(patient.email)))
            """;
    String PROVIDER_AHEAD = """
             (appointment.status in ('CONFIRMED', 'RESCHEDULE_REQUESTED') and slot.endsAt > :now)
            """;
    String PATIENT_AHEAD = """
             (appointment.status in ('PENDING', 'CONFIRMED', 'RESCHEDULE_REQUESTED') and slot.endsAt > :now)
            """;
    String SOONEST_FIRST = " order by slot.startsAt asc, appointment.id asc";
    String LATEST_FIRST = " order by slot.startsAt desc, appointment.id asc";

    @Query(VIEW_FROM + FOR_PROVIDER + " and " + NEEDS_RESPONSE + SOONEST_FIRST)
    Page<AppointmentEntity> findProviderRequests(@Param("ownerId") String ownerId, Pageable pageable);

    @Query(VIEW_FROM + FOR_PROVIDER + " and " + PROVIDER_AHEAD + " and not " + NEEDS_RESPONSE + SOONEST_FIRST)
    Page<AppointmentEntity> findProviderUpcoming(
            @Param("ownerId") String ownerId, @Param("now") Instant now, Pageable pageable);

    @Query(VIEW_FROM + FOR_PROVIDER + " and not " + PROVIDER_AHEAD + " and not " + NEEDS_RESPONSE + LATEST_FIRST)
    Page<AppointmentEntity> findProviderHistory(
            @Param("ownerId") String ownerId, @Param("now") Instant now, Pageable pageable);

    /** Every status, for times starting in [from, until). */
    @Query(VIEW_FROM + FOR_PROVIDER + " and slot.startsAt >= :from and slot.startsAt < :until" + SOONEST_FIRST)
    Page<AppointmentEntity> findProviderStartingWithin(
            @Param("ownerId") String ownerId,
            @Param("from") Instant from,
            @Param("until") Instant until,
            Pageable pageable);

    @Query(VIEW_FROM + FOR_PATIENT + " and " + PATIENT_AHEAD + SOONEST_FIRST)
    Page<AppointmentEntity> findPatientUpcoming(
            @Param("ownerId") String ownerId, @Param("now") Instant now, Pageable pageable);

    @Query(VIEW_FROM + FOR_PATIENT + " and not " + PATIENT_AHEAD + LATEST_FIRST)
    Page<AppointmentEntity> findPatientHistory(
            @Param("ownerId") String ownerId, @Param("now") Instant now, Pageable pageable);

    /** The appointments holding any of these times, for the administrator schedule. */
    java.util.List<AppointmentEntity> findByAvailabilitySlotIdIn(java.util.Collection<String> availabilitySlotIds);


    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select appointment from AppointmentEntity appointment where appointment.id = :id")
    Optional<AppointmentEntity> findByIdForUpdate(@Param("id") String id);

    Page<AppointmentEntity> findByPatientAccountId(String patientAccountId, Pageable pageable);

    Page<AppointmentEntity> findByProviderApplicationId(String providerApplicationId, Pageable pageable);

    Page<AppointmentEntity> findByProviderApplicationIdAndPatientAccountId(
            String providerApplicationId, String patientAccountId, Pageable pageable);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<AppointmentEntity> findFirstByPatientAccountIdAndProviderApplicationIdAndStatusInOrderByCreatedAtDesc(
            String patientAccountId, String providerApplicationId, Collection<String> statuses);

    boolean existsByPatientAccountIdAndProviderApplicationIdAndStatusIn(
            String patientAccountId, String providerApplicationId, Collection<String> statuses);

    boolean existsByPatientAccountId(String patientAccountId);

    boolean existsByProviderApplicationId(String providerApplicationId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("""
            select appointment from AppointmentEntity appointment,
                 ProviderAvailabilitySlotEntity slot
            where appointment.status = 'CONFIRMED'
              and appointment.availabilitySlotId = slot.id
              and slot.startsAt > :after
              and slot.startsAt <= :before
            order by slot.startsAt asc
            """)
    List<AppointmentEntity> findConfirmedAppointmentsStartingBetween(
            @Param("after") Instant after, @Param("before") Instant before);
}
