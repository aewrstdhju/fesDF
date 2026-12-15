package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Курсы, дающие временные бонусы к навыкам. */
public class KursoGoScreen extends ListFeedAppScreen {

    public KursoGoScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Курсы — временные бонусы к навыкам";
    }

    @Override
    protected String entryPrefix() {
        return "🎓";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "Курс 'Скоростная добыча' — +15% к скорости ломания",
                "Курс 'Эффективное земледелие' — +10% к урожаю",
                "Курс 'Боевые тактики' — +5% к урону на 1 час",
                "Сертификат получен: 'Мастер редстоуна'"
        };
    }
}
