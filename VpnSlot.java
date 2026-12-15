package com.vpncraft.data;

import net.minecraft.nbt.NbtCompound;

/** Один активный VPN-слот: какое приложение открыто и когда это закончится. */
public final class VpnSlot {
    public String appId;
    public VpnTier tier;
    public long expiresAtTick;

    public VpnSlot(String appId, VpnTier tier, long expiresAtTick) {
        this.appId = appId;
        this.tier = tier;
        this.expiresAtTick = expiresAtTick;
    }

    public boolean isActive(long currentTick) {
        return currentTick < expiresAtTick;
    }

    public NbtCompound toNbt() {
        NbtCompound nbt = new NbtCompound();
        nbt.putString("appId", appId);
        nbt.putString("tier", tier.name());
        nbt.putLong("expiresAtTick", expiresAtTick);
        return nbt;
    }

    public static VpnSlot fromNbt(NbtCompound nbt) {
        return new VpnSlot(
                nbt.getString("appId"),
                VpnTier.valueOf(nbt.getString("tier")),
                nbt.getLong("expiresAtTick")
        );
    }
}
