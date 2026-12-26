// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/moduleinfo/moduleinfo-data-type
// Fixture of codeunit 77521 "LT AC ModuleInfo Help" (tests/al-language/datatypes/moduleinfo/data-type/ACBc29ModuleNavApp.al): reads the ModuleInfo of this
// app from inside it. The app states all four links in its app.json.
// local object: GetCurrentModuleInfo must be called by code of the app that states the links.
// BC versions: 29

#if BC29PLUS // ModuleInfo.ContextSensitiveHelpUrl, EULA, Help and PrivacyStatement need runtime 18.0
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
