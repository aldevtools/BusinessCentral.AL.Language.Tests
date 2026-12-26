// Fixture of codeunit 77521 "LT AC ModuleInfo Help" (tests/al-language/session-system/ACBc29ModuleNavApp.al): reads the ModuleInfo of this
// app from inside it. The app states all four links in its app.json.

#if BC29PLUS
codeunit 86105 "SES Stated Links Reader"
{
    procedure CurrentModule(var Info: ModuleInfo)
    begin
        NavApp.GetCurrentModuleInfo(Info);
    end;

    procedure CurrentLinks(var ContextHelp: Text; var Eula: Text; var Help: Text; var Privacy: Text)
    var
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        ContextHelp := Info.ContextSensitiveHelpUrl();
        Eula := Info.EULA();
        Help := Info.Help();
        Privacy := Info.PrivacyStatement();
    end;
}
#endif
