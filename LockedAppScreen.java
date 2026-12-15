package com.vpncraft.client.gui;

import com.vpncraft.data.AppDefinition;
import com.vpncraft.item.ModItems;
import com.vpncraft.item.VpnCardItem;
import com.vpncraft.network.VpnPackets;
import net.fabricmc.fabric.api.client.networking.v1.ClientPlayNetworking;
import net.minecraft.client.gui.DrawContext;
import net.minecraft.client.gui.screen.Screen;
import net.minecraft.client.gui.widget.ButtonWidget;
import net.minecraft.item.ItemStack;
import net.minecraft.text.Text;

/**
 * Экран "Доступ ограничен" — показывается при клике на заблокированное
 * приложение. Ищет VPN-карту в инвентаре игрока и предлагает подключить.
 */
public class LockedAppScreen extends Screen {

    private final PhoneScreen parent;
    private final AppDefinition app;

    public LockedAppScreen(PhoneScreen parent, AppDefinition app) {
        super(Text.literal("Доступ ограничен"));
        this.parent = parent;
        this.app = app;
    }

    @Override
    protected void init() {
        addDrawableChild(ButtonWidget.builder(Text.literal("< Назад"), b -> close())
                .dimensions(8, 8, 60, 20)
                .build());

        int cardSlot = findVpnCardSlot();
        boolean hasCard = cardSlot >= 0;

        ButtonWidget connectBtn = ButtonWidget.builder(
                        hasCard ? Text.literal("Подключить VPN") : Text.literal("Нет VPN-карты"),
                        b -> {
                            if (cardSlot >= 0) {
                                ClientPlayNetworking.send(new VpnPackets.ActivateVpnPayload(app.id(), cardSlot));
                            }
                        })
                .dimensions(width / 2 - 70, height / 2 + 20, 140, 20)
                .build();
        connectBtn.active = hasCard;
        addDrawableChild(connectBtn);
    }

    private int findVpnCardSlot() {
        var inventory = this.client.player.getInventory();
        for (int i = 0; i < inventory.size(); i++) {
            ItemStack stack = inventory.getStack(i);
            if (stack.getItem() == ModItems.VPN_CARD) {
                return i;
            }
        }
        return -1;
    }

    @Override
    public void close() {
        this.client.setScreen(parent);
    }

    @Override
    public void render(DrawContext context, int mouseX, int mouseY, float delta) {
        context.fill(0, 0, width, height, 0xFF1A1A1A);
        super.render(context, mouseX, mouseY, delta);

        context.drawCenteredTextWithShadow(textRenderer,
                Text.literal(app.displayName() + " заблокирован"),
                width / 2, height / 2 - 30, 0xFFAA55);
        context.drawCenteredTextWithShadow(textRenderer,
                Text.literal("Нужен активный VPN-слот на это приложение"),
                width / 2, height / 2 - 14, 0xCCCCCC);
    }

    @Override
    public boolean shouldPause() {
        return false;
    }
}
