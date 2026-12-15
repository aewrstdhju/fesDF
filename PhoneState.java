package com.vpncraft.data;

import net.minecraft.nbt.NbtCompound;
import net.minecraft.nbt.NbtList;

import java.util.ArrayList;
import java.util.List;

/**
 * Данные телефона одного игрока: баланс SIM-коинов, активные VPN-слоты
 * и уровень телефона (сколько слотов максимум можно держать активными).
 */
public final class PhoneState {

    public int simCoins = 0;
    public int phoneLevel = 1; // 1 = один слот, 2 = два независимых слота
    public final List<VpnSlot> activeSlots = new ArrayList<>();

    public int maxSlots() {
        return phoneLevel >= 2 ? 2 : 1;
    }

    public boolean hasFreeSlot(long currentTick) {
        purgeExpired(currentTick);
        return activeSlots.size() < maxSlots();
    }

    public void purgeExpired(long currentTick) {
        activeSlots.removeIf(slot -> !slot.isActive(currentTick));
    }

    public boolean isAppUnlocked(String appId, long currentTick) {
        if (!AppRegistry.isBlocked(appId)) {
            return true; // свободное приложение, VPN не нужен
        }
        purgeExpired(currentTick);
        return activeSlots.stream().anyMatch(s -> s.appId.equals(appId));
    }

    /** Пытается открыть VPN-слот на указанное приложение. */
    public boolean tryActivateVpn(String appId, VpnTier tier, long currentTick) {
        if (simCoins < tier.price) return false;
        if (!hasFreeSlot(currentTick)) return false;

        simCoins -= tier.price;
        activeSlots.add(new VpnSlot(appId, tier, currentTick + tier.durationTicks));
        return true;
    }

    public NbtCompound toNbt() {
        NbtCompound nbt = new NbtCompound();
        nbt.putInt("simCoins", simCoins);
        nbt.putInt("phoneLevel", phoneLevel);
        NbtList slots = new NbtList();
        for (VpnSlot slot : activeSlots) {
            slots.add(slot.toNbt());
        }
        nbt.put("slots", slots);
        return nbt;
    }

    public static PhoneState fromNbt(NbtCompound nbt) {
        PhoneState state = new PhoneState();
        state.simCoins = nbt.getInt("simCoins");
        state.phoneLevel = Math.max(1, nbt.getInt("phoneLevel"));
        NbtList slots = nbt.getList("slots", NbtCompound.COMPOUND_TYPE);
        for (int i = 0; i < slots.size(); i++) {
            state.activeSlots.add(VpnSlot.fromNbt(slots.getCompound(i)));
        }
        return state;
    }
}
