package com.vpncraft.network;

import com.vpncraft.data.AppRegistry;
import com.vpncraft.data.PhoneDataState;
import com.vpncraft.data.PhoneState;
import com.vpncraft.data.VpnSlot;
import com.vpncraft.data.VpnTier;
import com.vpncraft.item.ModItems;
import com.vpncraft.item.VpnCardItem;
import net.fabricmc.fabric.api.networking.v1.PayloadTypeRegistry;
import net.fabricmc.fabric.api.networking.v1.ServerPlayNetworking;
import net.minecraft.item.ItemStack;
import net.minecraft.network.RegistryByteBuf;
import net.minecraft.network.codec.PacketCodec;
import net.minecraft.network.packet.CustomPayload;
import net.minecraft.server.network.ServerPlayerEntity;
import net.minecraft.util.Identifier;

import java.util.List;

/**
 * Сетевые пакеты мода (стиль CustomPayload из современного Fabric Networking API,
 * актуального на январь 2026 — для 26.3 сверьте точные имена классов).
 *
 * C2S RequestStatePayload   — клиент просит текущее состояние телефона
 * S2C SyncStatePayload      — сервер шлёт баланс + список активных слотов
 * C2S ActivateVpnPayload    — клиент просит активировать VPN-карту на приложение
 * S2C VpnResultPayload      — сервер отвечает, получилось ли
 */
public final class VpnPackets {

    private VpnPackets() {}

    // ---------- Payload records ----------

    public record RequestStatePayload() implements CustomPayload {
        public static final Id<RequestStatePayload> ID =
                new Id<>(Identifier.of("vpncraft", "request_state"));
        public static final PacketCodec<RegistryByteBuf, RequestStatePayload> CODEC =
                PacketCodec.unit(new RequestStatePayload());

        @Override
        public Id<? extends CustomPayload> getId() { return ID; }
    }

    public record SlotData(String appId, String tier, long expiresAtTick) {}

    public record SyncStatePayload(int simCoins, int phoneLevel, List<SlotData> slots) implements CustomPayload {
        public static final Id<SyncStatePayload> ID =
                new Id<>(Identifier.of("vpncraft", "sync_state"));
        public static final PacketCodec<RegistryByteBuf, SyncStatePayload> CODEC = PacketCodec.tuple(
                PacketCodec.of((v, buf) -> buf.writeInt(v), RegistryByteBuf::readInt), SyncStatePayload::simCoins,
                PacketCodec.of((v, buf) -> buf.writeInt(v), RegistryByteBuf::readInt), SyncStatePayload::phoneLevel,
                PacketCodec.of(VpnPackets::writeSlots, VpnPackets::readSlots), SyncStatePayload::slots,
                SyncStatePayload::new
        );

        @Override
        public Id<? extends CustomPayload> getId() { return ID; }
    }

    public record ActivateVpnPayload(String appId, int cardSlotIndex) implements CustomPayload {
        public static final Id<ActivateVpnPayload> ID =
                new Id<>(Identifier.of("vpncraft", "activate_vpn"));
        public static final PacketCodec<RegistryByteBuf, ActivateVpnPayload> CODEC = PacketCodec.tuple(
                PacketCodec.of((v, buf) -> buf.writeString(v), RegistryByteBuf::readString), ActivateVpnPayload::appId,
                PacketCodec.of((v, buf) -> buf.writeInt(v), RegistryByteBuf::readInt), ActivateVpnPayload::cardSlotIndex,
                ActivateVpnPayload::new
        );

        @Override
        public Id<? extends CustomPayload> getId() { return ID; }
    }

    public record VpnResultPayload(boolean success, String message) implements CustomPayload {
        public static final Id<VpnResultPayload> ID =
                new Id<>(Identifier.of("vpncraft", "vpn_result"));
        public static final PacketCodec<RegistryByteBuf, VpnResultPayload> CODEC = PacketCodec.tuple(
                PacketCodec.of((v, buf) -> buf.writeBoolean(v), RegistryByteBuf::readBoolean), VpnResultPayload::success,
                PacketCodec.of((v, buf) -> buf.writeString(v), RegistryByteBuf::readString), VpnResultPayload::message,
                VpnResultPayload::new
        );

        @Override
        public Id<? extends CustomPayload> getId() { return ID; }
    }

    // ---------- helpers for the slot list codec ----------

    private static void writeSlots(List<SlotData> slots, RegistryByteBuf buf) {
        buf.writeInt(slots.size());
        for (SlotData s : slots) {
            buf.writeString(s.appId());
            buf.writeString(s.tier());
            buf.writeLong(s.expiresAtTick());
        }
    }

    private static List<SlotData> readSlots(RegistryByteBuf buf) {
        int n = buf.readInt();
        List<SlotData> list = new java.util.ArrayList<>(n);
        for (int i = 0; i < n; i++) {
            list.add(new SlotData(buf.readString(), buf.readString(), buf.readLong()));
        }
        return list;
    }

    // ---------- registration ----------

    public static void registerCommon() {
        PayloadTypeRegistry.playC2S().register(RequestStatePayload.ID, RequestStatePayload.CODEC);
        PayloadTypeRegistry.playS2C().register(SyncStatePayload.ID, SyncStatePayload.CODEC);
        PayloadTypeRegistry.playC2S().register(ActivateVpnPayload.ID, ActivateVpnPayload.CODEC);
        PayloadTypeRegistry.playS2C().register(VpnResultPayload.ID, VpnResultPayload.CODEC);
    }

    public static void registerServerHandlers() {
        ServerPlayNetworking.registerGlobalReceiver(RequestStatePayload.ID, (payload, context) -> {
            ServerPlayerEntity player = context.player();
            context.server().execute(() -> sendStateTo(player));
        });

        ServerPlayNetworking.registerGlobalReceiver(ActivateVpnPayload.ID, (payload, context) -> {
            ServerPlayerEntity player = context.player();
            context.server().execute(() -> handleActivate(player, payload));
        });
    }

    private static void sendStateTo(ServerPlayerEntity player) {
        PhoneDataState dataState = PhoneDataState.get((net.minecraft.server.world.ServerWorld) player.getWorld());
        PhoneState state = dataState.getOrCreate(player.getUuid());
        long tick = player.getWorld().getTime();
        state.purgeExpired(tick);

        List<SlotData> slots = state.activeSlots.stream()
                .map(s -> new SlotData(s.appId, s.tier.name(), s.expiresAtTick))
                .toList();

        ServerPlayNetworking.send(player, new SyncStatePayload(state.simCoins, state.phoneLevel, slots));
    }

    private static void handleActivate(ServerPlayerEntity player, ActivateVpnPayload payload) {
        ItemStack cardStack = player.getInventory().getStack(payload.cardSlotIndex());
        boolean validCard = cardStack.getItem() == ModItems.VPN_CARD && !cardStack.isEmpty();

        if (!validCard || AppRegistry.get(payload.appId()) == null) {
            ServerPlayNetworking.send(player, new VpnResultPayload(false, "Некорректный запрос"));
            return;
        }

        VpnTier tier = VpnCardItem.tierOf(cardStack);
        PhoneDataState dataState = PhoneDataState.get((net.minecraft.server.world.ServerWorld) player.getWorld());
        PhoneState state = dataState.getOrCreate(player.getUuid());
        long tick = player.getWorld().getTime();

        boolean ok = state.tryActivateVpn(payload.appId(), tier, tick);
        if (ok) {
            cardStack.decrement(1);
            dataState.markDirtyFor(player.getUuid());
            ServerPlayNetworking.send(player, new VpnResultPayload(true, "VPN подключён: " + payload.appId()));
        } else {
            ServerPlayNetworking.send(player, new VpnResultPayload(false, "Нет свободного слота или не хватает карты"));
        }

        sendStateTo(player);
    }
}
