class Extended_PreStart_EventHandlers {
    class ADDON {
        init = QUOTE(call COMPILE_SCRIPT(XEH_preStart));
    };
};

class Extended_PreInit_EventHandlers {
    class ADDON {
        init = QUOTE(call COMPILE_SCRIPT(XEH_preInit));
    };
};

class Extended_PostInit_EventHandlers {
    class ADDON    {
        init = QUOTE(call COMPILE_SCRIPT(XEH_postInit));
    };
};

class Extended_Killed_EventHandlers {
    class Man {
        ADDON = QUOTE(call FUNC(onPlayerKilled));
    };
};

class Extended_DisplayLoad_EventHandlers {
    class RscDisplayArsenal {
        ADDON = QUOTE(call FUNC(arsenalOpen));
    };
    class RscDisplayAVTerminal {
        ADDON = QUOTE(call FUNC(avTerminalDisplayLoad));
    };
    class RscDisplayEGSpectator {
        ADDON = QUOTE(call FUNC(spectatorEGDisplayLoad));
    };
    // Escape → Options: adds the ACRE Microphone Test button
    class RscDisplayOptions {
        ADDON = QUOTE(call FUNC(optionsDisplayLoad));
    };
};

class Extended_DisplayUnload_EventHandlers {
    class RscDisplayArsenal {
        ADDON = QUOTE(call FUNC(arsenalClose));
    };
    class RscDisplayEGSpectator {
        ADDON = QUOTE(call FUNC(spectatorEGDisplayUnload));
    };
};
