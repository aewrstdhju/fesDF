package com.vpncraft.item;

import net.minecraft.entity.player.PlayerEntity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.item.Items;
import net.minecraft.util.Hand;
import net.minecraft.util.TypedActionResult;
import net.minecraft.world.World;

/**
 * Предмет "смартфон". По ПКМ открывает кастомный GUI (PhoneScreen) —
 * открытие происходит только на клиенте, см. com.vpncraft.client.VPNCraftClient.
 */
public class PhoneItem extends Item {

    public PhoneItem(Settings settings) {
        super(settings);
    }

    @Override
    public TypedActionResult<ItemStack> use(World world, PlayerEntity user, Hand hand) {
        ItemStack stack = user.getStackInHand(hand);

        if (world.isClient) {
            com.vpncraft.client.PhoneClientHandler.openPhoneScreen();
        }

        return TypedActionResult.success(stack, world.isClient());
    }

    /** Рецепт крафта: железный слиток + стекло + редстоун (см. data/recipe/smartphone.json). */
    public static Item.Settings craftingMaterialsHint() {
        // Заглушка-документация: сам рецепт лежит в src/main/resources/data/vpncraft/recipe/smartphone.json
        return new Item.Settings();
    }
}
