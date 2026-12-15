package com.vpncraft.client.gui.apps;

import com.vpncraft.client.gui.PhoneScreen;
import com.vpncraft.data.AppDefinition;

/** Live-трансляции боссов; донаты = валюта (пассивный доход при просмотре). */
public class StreamItScreen extends ListFeedAppScreen {

    public StreamItScreen(PhoneScreen parent, AppDefinition app) {
        super(parent, app);
    }

    @Override
    protected String subtitle() {
        return "Стримы боссов — донаты в SIM-коины";
    }

    @Override
    protected String entryPrefix() {
        return "🔴";
    }

    @Override
    protected String[] entries() {
        return new String[]{
                "LIVE: Эндер-дракон — 340 зрителей",
                "LIVE: Иссушитель в арене — 212 зрителей",
                "Запись: рейд на крепость незера",
                "Расписание: PvP-турнир в субботу"
        };
    }
}
