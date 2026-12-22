; Language preference defaults to the Windows UI language.
CurrentLanguage() {
    static language := ResolveLanguage()
    return language
}

ResolveLanguage() {
    for argument in A_Args {
        if (argument = "--language=zh")
            return "zh"
        if (argument = "--language=en")
            return "en"
    }
    preference := IniRead(A_ScriptDir "\modules.ini", "Interface", "Language", "system")
    if (preference = "zh" || preference = "en")
        return preference
    return (Integer("0x" A_Language) & 0x3FF) = 0x04 ? "zh" : "en"
}

T(chinese, english) {
    return CurrentLanguage() = "zh" ? chinese : english
}
