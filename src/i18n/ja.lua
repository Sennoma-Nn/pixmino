local i18n = {}

i18n.info = {
    id = "ja",
    name = "ﾆﾎﾝｺﾞ"
}

i18n.text = {
    SELECT_LANGUAGE = "ｹﾞﾝｺﾞ ｾﾝﾀｸ",

    BACK_TIP = "⎋ ﾓﾄﾞﾙ",
    RESTART_TIP = "ﾍﾝｺｳﾊ ｻｲｷﾄﾞｳｺﾞﾆ ﾕｳｺｳﾆ ﾅﾘﾏｽ",
    PRESS_KEY_TIP = "ｷｰｦ ｵｼﾃ...",
    CLEAR_KEY_TIP = "%s ｦ ｵｼﾃ ｷｰﾊﾞｲﾝﾃﾞｨﾝｸﾞｦ ｸﾘｱ｡",

    RESET = "ﾘｾｯﾄ",
    RESET_DESC = "ｾｯﾃｲｦ ﾃﾞﾌｫﾙﾄﾆ ﾓﾄﾞｽ｡",

    YES_SYMBOL = "◯",
    NO_SYMBOL = "✕",

    READY = "ﾚﾃﾞｨ",
    GO = "ｺﾞｰ",

    START = "ｽﾀｰﾄ",
    START_DESC = "ｹﾞｰﾑ ｽﾀｰﾄ!",

    ABOUT = "ｾﾂﾒｲ",
    ABOUT_DESC = "ﾋﾟｸｾﾐﾉﾆ ﾂｲﾃ｡",

    ABOUT_GAME = "ｹﾞｰﾑ",
    ABOUT_GAME_DESC = "ﾋﾟｸｾﾐﾉ %s\r\n\nLOVEﾃﾞ ｻｸｾｲ｡",

    ENVIRONMENT = "ｶﾝｷｮｳ",
    ENVIRONMENT_DESC = "ｶﾝｷｮｳ:\r\n\nLOVE   %s\r\n%s\r\n%s\r\nOS     %s\r\n\nGOTO FORWARD   %s\r\nGOTO BACKWARD  %s\r\nBIT OPERATOR   %s\r\nIDIV OPERATOR  %s",

    SOURCE = "ｿｰｽ",
    SOURCE_DESC = "ｿｰｽ ｺｰﾄﾞ:\r\n\nGitHub:\r\nSennoma-Nn/pixmino\r\n\nGPLv3 ﾗｲｾﾝｽﾃﾞ ｺｳｶｲ｡\r\n🄯 2026 Sennoma-Nn",

    SP_THANKS = "SP.ｻﾝｸｽ",
    SP_THANKS_DESC = "ｽﾍﾟｼｬﾙ ｻﾝｸｽ",

    CONTRIBUTORS = "ｺｳｹﾝｼｬ",
    CONTRIBUTORS_DESC = "ｺｳｹﾝｼｬ",

    AGENTS = "AGENTS",
    AGENTS_DESC = "AI Agents",

    CONTRIB_SENNOMA = "SENNOMA",
    CONTRIB_SENNOMA_DESC = "‾‾ Sennoma-Nn ‾‾\r\n\nﾋﾟｸｾﾐﾉ ﾉ ｻｸｾｲｼｬ｡",

    CONTRIB_JEXJWS = "JEXJWS",
    CONTRIB_JEXJWS_DESC = "‾‾ Jexjws ‾‾\r\n\nWeb ﾀｲｵｳｦ ｺｳｹﾝ｡",

    SP_PUSH = "PUSH",
    SP_PUSH_DESC = "Ulydev:\r\n\nLOVE ﾖｳﾉ ﾗｲﾌﾞﾗﾘ Push｡\r\n(MIT)",

    SP_NATIVEFS = "NATIVEFS",
    SP_NATIVEFS_DESC = "Engineer Smith:\r\n\nLÖVE ｻﾝﾄﾞﾎﾞｯｸｽ ｶﾞｲﾉ\r\nﾌｧｲﾙ ｼｽﾃﾑ ﾗｲﾌﾞﾗﾘ｡ (MIT)",

    SP_JSON = "JSON",
    SP_JSON_DESC = "rxi:\r\n\nLua ﾖｳﾉ JSON ﾗｲﾌﾞﾗﾘ｡ (MIT)",

    SP_IBFULL = "IB-FULL",
    SP_IBFULL_DESC = "Soda 261:\r\n\nｹﾞｰﾑ ｼﾞｮｳﾎｳ ﾋｮｳｼﾞ ﾖｳﾉ\r\n｢IB-FULL｣ ﾌｫﾝﾄ ｾｲｻｸ｡",

    SP_QUANPIXEL = "QUANPIXEL",
    SP_QUANPIXEL_DESC = "Galmuri8, Chill Bitmap,\r\nDiaowinner:\r\n\nﾁｭｳｺﾞｸｺﾞ ﾖｳﾉ ｢QuanPixel 8px｣\r\nﾌｫﾝﾄ｡ (OFL 1.1)",

    NAME_MILKYAO = "MilkYao",

    SP_BGM = "BGM",
    SP_BGM_DESC = "MilkYao:\r\n\nｹﾞｰﾑ ｾﾞﾝﾌﾞﾉ BGMｦ ｾｲｻｸ｡",

    SP_SFX = "SFX",
    SP_SFX_DESC = "mOsh:\r\n\n8BIT SFX ﾗｲﾌﾞﾗﾘ｡ (CC0)",

    SP_DEEPSEEK = "DEEPSEEK",
    SP_DEEPSEEK_DESC = "DeepSeek:\r\n\nｺｰﾄﾞ ﾚﾋﾞｭｰ､ﾎｶﾝ､ｲﾁﾌﾞﾉ ｺｰﾄﾞ\r\nｻｸｾｲﾆ ｼﾖｳ｡",

    SP_CHATGPT = "CHAT-GPT",
    SP_CHATGPT_DESC = "ChatGPT:\r\n\nWeb ﾀｲｵｳﾉ ｲﾁﾌﾞﾉ ｺｰﾄﾞｦ\r\nｶﾝｾｲ｡",

    PAUSE = "ﾎﾟｰｽﾞ",
    GAME_OVER = "ｹﾞｰﾑｵｰﾊﾞｰ",
    CLEAR = "ｸﾘｱ",
    BEST = "ﾍﾞｽﾄ",
    CONTINUE = "ｺﾝﾃｨﾆｭｰ",
    RESTART = "ﾘｽﾀｰﾄ",
    QUIT = "ｼｭｳﾘｮｳ",
    QUIT_DESC = "ｼｭｳﾘｮｳ｡",

    SETTINGS = "ｾｯﾃｲ",
    SETTINGS_DESC = "ｹﾞｰﾑ ｾｯﾃｲｦ ﾁｮｳｾｲ｡\r\n\n◄ X ► ←/→ ﾃﾞ ｺｳﾓｸｦ ﾍﾝｺｳ\r\n- X - ↩ ﾃﾞ ｷﾘｶｴ\r\n[ X ] ↩ ﾉ ｱﾄﾆ ｷｰｦ ﾆｭｳﾘｮｸ",

    JMP_CTRL = "ｿｳｻ",
    JMP_GAME_KEYS = "ｹﾞｰﾑ ｷｰ",
    JMP_MENU_KEYS = "ﾒﾆｭｰ ｷｰ",

    DISPLAY = "ﾋｮｳｼﾞ",
    DISPLAY_DESC = "ﾋｮｳｼﾞ ｾｯﾃｨﾝｸﾞｦ ﾁｮｳｾｲ｡",

    SOUND = "ｻｳﾝﾄﾞ",
    SOUND_DESC = "ｵﾄ ｾｯﾃｨﾝｸﾞｦ ﾁｮｳｾｲ｡",

    INPUT = "ｲﾝﾌﾟｯﾄ",
    INPUT_DESC = "ｲﾝﾌﾟｯﾄ ｾｯﾃｨﾝｸﾞｦ ﾁｮｳｾｲ｡",

    GAME = "ｹﾞｰﾑ",
    GAME_DESC = "ｹﾞｰﾑﾉ ｿﾉﾀ ｾｯﾃｲ｡",

    ALLOW_SCRIPT = "MOD ｷｮｶ",
    ALLOW_SCRIPT_DESC = "ｶｽﾀﾑﾓｰﾄﾞ･ｽｷﾝ･ｵｰﾄｽｸﾘﾌﾟﾄﾅﾄﾞﾉ\r\nﾛｰﾄﾞｦ ｷｮｶｼﾏｽ｡\r\nﾅﾆｦ ｼﾃｲﾙｶ ﾘｶｲｼﾀｳｴﾃﾞ\r\nﾂｶｯﾃｸﾀﾞｻｲ｡\r\nﾀﾆﾝﾉ ｽｸﾘﾌﾟﾄﾊ ｱﾝｾﾞﾝｶ\r\nﾋﾄﾂﾋﾄﾂ ｶｸﾆﾝｼﾃｸﾀﾞｻｲ｡\r\nﾐﾚﾋﾞｭｰﾉ ｽｸﾘﾌﾟﾄﾊ\r\nﾎﾝﾄｳﾆ ｷｹﾝﾃﾞｽ!",

    FIXED_STEP = "ｺﾃｲｽﾃｯﾌﾟ",
    FIXED_STEP_DESC = "ｺｳｾｲﾄﾞﾉ ｿｳｻｶﾞ ﾋﾂﾖｳﾅ ﾊﾞｱｲ､\r\nﾌｶｸﾃｲﾅ ﾕﾗｷﾞ ﾆﾖﾘ ﾔﾔ\r\nﾌｱﾝﾃｲﾆ ﾅﾙｺﾄｶﾞ ｱﾙ｡ ONﾆｽﾙﾄ\r\nﾛｼﾞｯｸｦ 60Hzﾆ ｺﾃｲｼﾃ ｼﾞｯｺｳ｡\r\nﾘﾌﾚｯｼｭ ﾚｰﾄﾆ ｴｲｷｮｳ ｻﾚﾅｲ｡",

    ROTATION_SYSTEM = "ｶｲﾃﾝｼｽﾃﾑ",
    ROTATION_SYSTEM_DESC = "ﾐﾉﾉ ｶｲﾃﾝ ｼｽﾃﾑｦ ｾﾝﾀｸ｡",

    CONSOLE = "ｺﾝｿｰﾙ",
    CONSOLE_DESC = "ﾃﾞﾊﾞｯｸﾞ ｺﾝｿｰﾙｦ ﾋﾗｸ｡",

    FULLSCREEN = "ﾌﾙｽｸﾘｰﾝ",
    FULLSCREEN_DESC = "ﾌﾙｽｸﾘｰﾝ ﾋｮｳｼﾞｦ ｷﾘｶｴ｡",

    BACKGROUND = "ﾊｲｹｲ",
    BACKGROUND_DESC = "ﾊｲｹｲｦ ｾﾝﾀｸ｡",

    PLAYFIELD_ALPHA = "PF.ｱﾙﾌｧ",
    PLAYFIELD_ALPHA_DESC = "ﾌｨｰﾙﾄﾞ ﾊｲｹｲﾉ ﾌﾄｳﾒｲﾄﾞｦ ｾｯﾃｲ｡",

    LANGUAGE = "ｹﾞﾝｺﾞ",
    LANGUAGE_DESC = "ﾋｮｳｼﾞ ｹﾞﾝｺﾞｦ ｾﾝﾀｸ｡",

    MUSIC_VOL = "ｵﾝｶﾞｸ VOL",
    MUSIC_VOL_DESC = "ｵﾝｶﾞｸﾉ ﾎﾞﾘｭｰﾑｦ ｾｯﾃｲ｡",

    SFX_VOL = "ｺｳｶｵﾝ VOL",
    SFX_VOL_DESC = "ｺｳｶｵﾝﾉ ﾎﾞﾘｭｰﾑｦ ｾｯﾃｲ｡",

    DAS = "ASD",
    DAS_DESC = "‾‾ Auto Shift Delay ‾‾\r\n\nｲﾄﾞｳｷｰｦ ｵｼﾃｶﾗ､ ﾐﾉｶﾞ\r\nｲｯﾃｲ ｿｸﾄﾞﾃﾞ ｼﾞﾄﾞｳ ﾚﾝｿﾞｸ\r\nｲﾄﾞｳｦ ｶｲｼｽﾙﾏﾃﾞﾉ ｼﾞｶﾝ｡",

    ARR = "ASP",
    ARR_DESC = "‾‾ Auto Shift Period ‾‾\r\n\nﾐﾉｶﾞ ｲｯﾃｲ ｿｸﾄﾞﾃﾞ\r\nｼﾞﾄﾞｳ ﾚﾝｿﾞｸｲﾄﾞｳｽﾙｱｲﾀﾞﾉ\r\nｲﾄﾞｳ ｶﾝｶｸ｡",

    DP_ARR = "DP.ASP",
    DP_ARR_DESC = "‾‾ Drop Auto Shift Period ‾\r\n\nｿﾌﾄﾄﾞﾛｯﾌﾟｦ ｵｼﾃｶﾗ ﾊｼﾞﾏﾙ\r\nﾚﾝｿﾞｸ ｶｺｳﾉ 2ｶｲﾉ\r\nｶｺｳ ﾉ ｱｲﾀﾞﾉ ｼﾞｶﾝﾃﾞｽ｡",

    DP_LOCK = "DP.LOCK",
    DP_LOCK_DESC = "‾‾ Drop Lock ‾‾\r\n\nONﾆ ｽﾙﾄ､ ｿﾌﾄﾄﾞﾛｯﾌﾟﾃﾞ\r\nｼﾀﾆ ﾌﾞﾛｯｸｶﾞ ｱﾙﾄ､ ｽｸﾞ ﾛｯｸ｡",

    BMR = "BLK.RETRY",
    BMR_DESC = "‾‾ ｲﾄﾞｳ ﾌﾞﾛｯｸ ﾘﾄﾗｲ ‾‾\r\n\r\nｲﾄﾞｳｶﾞ ﾌﾞﾛｯｸ ｻﾚﾀﾄｷ\r\nASD/ASP ﾏﾁﾆ ﾊｲﾗﾅｲ｡\r\nｺｳｼﾞｭｳﾘｮｸ･ｺｳASPﾃﾞﾉ\r\nﾉﾎﾞﾘﾉ ｼｯﾊﾟｲｦ ﾌｾｷﾞﾏｽ｡",

    PREOP = "ｾﾝｺｳ",
    PREOP_DESC = "‾‾ ｾﾝｺｳﾆｭｳﾘｮｸ ‾‾\r\n\nｱﾀﾗｼｲﾐﾉｶﾞ ｽﾎﾟｰﾝｽﾙﾄｷﾆ ｷｰｦ\r\nｵｻｴﾃ ｲﾙﾄ ｶｲﾃﾝ･ｲﾄﾞｳ･ﾎｰﾙﾄﾞｶﾞ\r\nﾊﾂﾄﾞｳ｡",

    SPAWN_MARK = "ｽﾎﾟｰﾝ",
    SPAWN_MARK_DESC = "ﾌｨｰﾙﾄﾞｼﾞｮｳﾆ ﾂｷﾞﾉ ﾐﾉｶﾞ\r\nﾃﾞﾙ ｲﾁﾄ ｶﾀﾁｦ ﾏｰｸ｡",

    KEY_INFO = "ｷｰﾋｮｳｼﾞ",
    KEY_INFO_DESC = "ﾌﾟﾚｲﾁｭｳ ｶﾞﾒﾝ ｼﾞｮｳﾌﾞﾆ\r\nｵｼﾀ ｷｰｦ ﾋｮｳｼﾞ｡",

    EZ_READ = "ﾖﾐﾔｽｸ",
    EZ_READ_DESC = "ｸﾄｳﾃﾝ､ ﾀﾞｸｵﾝ ﾊﾝﾀﾞｸｵﾝ､\r\nｷｰ ｷｺﾞｳﾆ ｲﾛｦ ﾂｹﾃ ﾖﾐﾔｽｸ｡",

    SKIN = "ｽｷﾝ",
    SKIN_DESC = "ﾌﾞﾛｯｸﾉ ｽｷﾝｦ ｾﾝﾀｸ｡",

    SPLIT_MINOS = "ﾐﾉ ｾﾂﾀﾞﾝ",
    SPLIT_MINOS_DESC = "ﾐﾉﾉ ﾏﾝﾅｶｶﾞ ｹｻﾚﾀﾗ､\r\nｳｴﾄ ｼﾀﾊ ﾂﾅｶﾞﾘﾏｾﾝ｡",

    BLOCK_CONNECT = "ｾﾂｿﾞｸ",
    BLOCK_CONNECT_DESC = "ｵﾅｼﾞ ﾐﾉﾉ ﾌﾞﾛｯｸｶﾞ\r\nﾄﾞｳ ｾﾂｿﾞｸ ｽﾙｶ ｾﾝﾀｸ｡",

    MINO_COLOR = "ﾐﾉ ｲﾛ",
    MINO_COLOR_DESC = "ｶｸ ﾐﾉﾉ ｲﾛｦ ﾁｮｳｾｲ｡",

    MINO_COLOR_SETTING_DESC = "%s ﾐﾉﾉ ｲﾛｦ ﾁｮｳｾｲ｡",

    COLOR_R = "ｱｶ",
    COLOR_R_DESC = "%s ﾐﾉﾉ ｱｶﾉ ﾘｮｳｦ ﾁｮｳｾｲ｡",

    COLOR_G = "ﾐﾄﾞﾘ",
    COLOR_G_DESC = "%s ﾐﾉﾉ ﾐﾄﾞﾘﾉ ﾘｮｳｦ ﾁｮｳｾｲ｡",

    COLOR_B = "ｱｵ",
    COLOR_B_DESC = "%s ﾐﾉﾉ ｱｵﾉ ﾘｮｳｦ ﾁｮｳｾｲ｡",

    CCW = "ﾋﾀﾞﾘｶｲﾃﾝ",
    CW = "ﾐｷﾞｶｲﾃﾝ",
    ROT180 = "180ﾄﾞ",
    HOLD = "ﾎｰﾙﾄﾞ",
    HARD_DROP = "ﾊｰﾄﾞDP.",
    SOFT_DROP = "ｿﾌﾄDP.",
    SOFT_DROP_BOTTOM = "SD.BTM.",
    LEFT = "ﾋﾀﾞﾘ",
    RIGHT = "ﾐｷﾞ",

    MENU_UP = "ｳｴ",
    MENU_DOWN = "ｼﾀ",
    MENU_NEXT = "ﾂｷﾞ",
    MENU_PREV = "ﾏｴ",
    MENU_RESET = "ﾘｾｯﾄ",
    MENU_DELETE = "ｻｸｼﾞｮ",

    MARATHON = "ﾏﾗｿﾝ",
    MARATHON_DESC = "150 ﾗｲﾝｦ ｸﾘｱ､\r\nｽｺｱｦ ﾈﾗｴ､ ﾓｯﾄ ﾀｶｸ!",

    SPRINT = "ｽﾌﾟﾘﾝﾄ",
    SPRINT_DESC = "40 ﾗｲﾝｦ ｸﾘｱ､\r\nﾊﾔｻｦ ｷｿｴ､ ﾊﾔｲﾎﾄﾞ ｲｲ!",

    MASTER = "ﾏｽﾀｰ",
    MASTER_DESC = "300 ﾗｲﾝｦ ｸﾘｱ､\r\nﾐﾉｶﾞ ｿｸｻﾞﾆ ﾗｯｶ､\r\nｿｳｻ ｼﾞｶﾝｶﾞ ﾐｼﾞｶｸ ﾅﾙ!",

    NO_MOVE = "ｲﾄﾞｳﾌﾉｳ!?",

    JMP_CTRL_DESC = "ｿｳｻｦ ﾁｮｳｾｲ｡",
    JMP_KEYS_DESC = "ｶｸ ｱｸｼｮﾝﾆ ｷｰｦ ﾌﾘｱﾃﾙ｡",

    CCW_DESC = "ﾋﾀﾞﾘ ｶｲﾃﾝ｡",
    CW_DESC = "ﾐｷﾞ ｶｲﾃﾝ｡",
    ROT180_DESC = "180ﾄﾞ ｶｲﾃﾝ｡",
    HOLD_DESC = "ﾐﾉｦ ﾎｰﾙﾄﾞ｡",
    HARD_DROP_DESC = "ｽｸﾞ ﾗｯｶ｡",
    SOFT_DROP_DESC = "ｼﾀﾍ ﾄﾞﾛｯﾌﾟ｡",
    SOFT_DROP_BOTTOM_DESC = "ｻｲﾃｲﾌﾞ ﾏﾃﾞ ｵﾄｽｶﾞ ﾛｯｸ ｼﾅｲ｡",
    LEFT_DESC = "ﾋﾀﾞﾘﾍ ﾑｰﾌﾞ｡",
    RIGHT_DESC = "ﾐｷﾞﾍ ﾑｰﾌﾞ｡",

    MENU_UP_DESC = "ｾﾝﾀｸｦ ｳｴﾍ｡",
    MENU_DOWN_DESC = "ｾﾝﾀｸｦ ｼﾀﾍ｡",
    MENU_NEXT_DESC = "ﾂｷﾞﾉ ｱﾀｲ/ｺｳﾓｸ｡",
    MENU_PREV_DESC = "ﾏｴﾉ ｱﾀｲ/ｺｳﾓｸ｡",
    MENU_RESET_DESC = "ﾃﾞﾌｫﾙﾄ ﾆ ﾓﾄﾞｽ｡",
    MENU_DELETE_DESC = "ｷｰ ﾊﾞｲﾝﾃﾞｨﾝｸﾞｦ ｸﾘｱ｡",
}

return i18n
