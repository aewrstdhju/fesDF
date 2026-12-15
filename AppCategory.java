package com.vpncraft.data;

/**
 * 9 категорий, на которые делятся 23 приложения телефона.
 * Используется и для группировки VPN-карт (см. VpnTier.scope / Flex-карты
 * в дизайн-документе): одна Flex-карта открывает любое приложение СВОЕЙ
 * категории.
 */
public enum AppCategory {
    VIDEO,
    MESSENGER,
    CLOUD,
    PHOTO,
    SHORT_VIDEO,
    MICROBLOG_FORUM,
    SOCIAL_PORTFOLIO,
    MUSIC,
    WORK_LEARNING,
    IDEAS,
    STREAMING,
    CALLS,
    CODE
}
