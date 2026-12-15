package com.vpncraft.data;

import net.minecraft.nbt.NbtCompound;
import net.minecraft.nbt.NbtList;
import net.minecraft.server.world.ServerWorld;
import net.minecraft.world.PersistentState;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

/**
 * Хранилище PhoneState для всех игроков мира, сохраняется в level.dat-поддиректории.
 *
 * ВНИМАНИЕ: точная сигнатура PersistentState (Type<T>, Codec и т.д.) менялась
 * между версиями Minecraft. Этот файл написан по API модели "старого стиля"
 * (ручная сериализация в NbtCompound через getPersistentStateManager().getOrCreate(...)).
 * Для MC 26.3 (версия вышла после среза моих знаний, январь 2026) сверьтесь
 * с актуальным API PersistentState в маппингах Yarn и поправьте регистрацию
 * при необходимости — сама логика (Map<UUID, PhoneState>) не изменится.
 */
public class PhoneDataState extends PersistentState {

    private static final String KEY = "vpncraft_phone_data";

    private final Map<UUID, PhoneState> playerStates = new HashMap<>();

    public static PhoneDataState get(ServerWorld world) {
        return world.getPersistentStateManager().getOrCreate(
                new Type<>(PhoneDataState::new, PhoneDataState::createFromNbt, null),
                KEY
        );
    }

    public PhoneState getOrCreate(UUID playerId) {
        return playerStates.computeIfAbsent(playerId, id -> new PhoneState());
    }

    public void markDirtyFor(UUID playerId) {
        markDirty();
    }

    private static PhoneDataState createFromNbt(NbtCompound tag) {
        PhoneDataState state = new PhoneDataState();
        NbtList players = tag.getList("players", NbtCompound.COMPOUND_TYPE);
        for (int i = 0; i < players.size(); i++) {
            NbtCompound entry = players.getCompound(i);
            UUID id = entry.getUuid("id");
            state.playerStates.put(id, PhoneState.fromNbt(entry.getCompound("state")));
        }
        return state;
    }

    @Override
    public NbtCompound writeNbt(NbtCompound tag) {
        NbtList players = new NbtList();
        for (Map.Entry<UUID, PhoneState> entry : playerStates.entrySet()) {
            NbtCompound wrapper = new NbtCompound();
            wrapper.putUuid("id", entry.getKey());
            wrapper.put("state", entry.getValue().toNbt());
            players.add(wrapper);
        }
        tag.put("players", players);
        return tag;
    }
}
