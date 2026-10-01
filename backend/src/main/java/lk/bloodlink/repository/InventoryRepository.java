package lk.bloodlink.repository;

import lk.bloodlink.model.entity.Inventory;
import lk.bloodlink.model.enums.BloodComponent;
import lk.bloodlink.model.enums.BloodType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface InventoryRepository extends JpaRepository<Inventory, UUID> {
    @Query("SELECT i FROM Inventory i WHERE i.bank.id = :bankId")
    List<Inventory> findByBankId(@Param("bankId") UUID bankId);

    @Query("SELECT i FROM Inventory i WHERE i.bank.id = :bankId AND i.bloodType = :bloodType AND i.component = :component")
    Optional<Inventory> findByBankIdAndBloodTypeAndComponent(
            @Param("bankId") UUID bankId,
            @Param("bloodType") BloodType bloodType,
            @Param("component") BloodComponent component);

    @Query("SELECT i FROM Inventory i WHERE i.bank.id = :bankId AND i.unitsAvailable < :threshold")
    List<Inventory> findByBankIdAndUnitsAvailableLessThan(
            @Param("bankId") UUID bankId,
            @Param("threshold") int threshold);
}
