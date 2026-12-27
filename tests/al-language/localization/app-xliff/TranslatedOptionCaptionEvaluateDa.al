// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-work-with-translation-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT OC Row" (TranslatedOptionCaptionRowDa.al), "LT OC Base" (AL Language XApp C)
// Probe: al-runner issues 10064 (outside reporter) and 10095; measured with a standalone app on BC 28.5; this pull request run measures the corpus form on 27.5, 28.5 and 29.0.
// Facts: Evaluate of Danish, English, source and member texts,
//   under 1030 and 1033, for an own field, an OptionCaption with fewer, more or blank entries, none, a field modified or added by an
//   extension of the table's app, and the same three on a table of another app. The asserted values are the record of each case.
// BC versions: 27+

codeunit 78960 "LT OC Evaluate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure OptionEvaluate_OwnField_Danish()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.P := 0;
        if Evaluate(Row.P, 'da P Posted') then
            Observer.Observe('P_1030.danish', Format(Row.P, 0, 9))
        else
            Observer.Observe('P_1030.danish', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'en P Posted') then
            Observer.Observe('P_1030.english', Format(Row.P, 0, 9))
        else
            Observer.Observe('P_1030.english', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'P Posted') then
            Observer.Observe('P_1030.source', Format(Row.P, 0, 9))
        else
            Observer.Observe('P_1030.source', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'Posted') then
            Observer.Observe('P_1030.member', Format(Row.P, 0, 9))
        else
            Observer.Observe('P_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('P_1030.danish', '1');
        Observer.Expect('P_1030.english', 'false');
        Observer.Expect('P_1030.source', 'false');
        Observer.Expect('P_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_OwnField_English()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.P := 0;
        if Evaluate(Row.P, 'da P Posted') then
            Observer.Observe('P_1033.danish', Format(Row.P, 0, 9))
        else
            Observer.Observe('P_1033.danish', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'en P Posted') then
            Observer.Observe('P_1033.english', Format(Row.P, 0, 9))
        else
            Observer.Observe('P_1033.english', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'P Posted') then
            Observer.Observe('P_1033.source', Format(Row.P, 0, 9))
        else
            Observer.Observe('P_1033.source', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'Posted') then
            Observer.Observe('P_1033.member', Format(Row.P, 0, 9))
        else
            Observer.Observe('P_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('P_1033.danish', 'false');
        Observer.Expect('P_1033.english', '1');
        Observer.Expect('P_1033.source', 'false');
        Observer.Expect('P_1033.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_FewerEntries_Danish()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.F := 0;
        if Evaluate(Row.F, 'da F Posted') then
            Observer.Observe('F_1030.danish', Format(Row.F, 0, 9))
        else
            Observer.Observe('F_1030.danish', 'false');
        Row.F := 0;
        if Evaluate(Row.F, 'en F Posted') then
            Observer.Observe('F_1030.english', Format(Row.F, 0, 9))
        else
            Observer.Observe('F_1030.english', 'false');
        Row.F := 0;
        if Evaluate(Row.F, 'F Posted') then
            Observer.Observe('F_1030.source', Format(Row.F, 0, 9))
        else
            Observer.Observe('F_1030.source', 'false');
        Row.F := 0;
        if Evaluate(Row.F, 'Posted') then
            Observer.Observe('F_1030.member', Format(Row.F, 0, 9))
        else
            Observer.Observe('F_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('F_1030.danish', '1');
        Observer.Expect('F_1030.english', 'false');
        Observer.Expect('F_1030.source', 'false');
        Observer.Expect('F_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_FewerEntries_English()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.F := 0;
        if Evaluate(Row.F, 'da F Posted') then
            Observer.Observe('F_1033.danish', Format(Row.F, 0, 9))
        else
            Observer.Observe('F_1033.danish', 'false');
        Row.F := 0;
        if Evaluate(Row.F, 'en F Posted') then
            Observer.Observe('F_1033.english', Format(Row.F, 0, 9))
        else
            Observer.Observe('F_1033.english', 'false');
        Row.F := 0;
        if Evaluate(Row.F, 'F Posted') then
            Observer.Observe('F_1033.source', Format(Row.F, 0, 9))
        else
            Observer.Observe('F_1033.source', 'false');
        Row.F := 0;
        if Evaluate(Row.F, 'Posted') then
            Observer.Observe('F_1033.member', Format(Row.F, 0, 9))
        else
            Observer.Observe('F_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('F_1033.danish', 'false');
        Observer.Expect('F_1033.english', '1');
        Observer.Expect('F_1033.source', 'false');
        Observer.Expect('F_1033.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_MoreEntries_Danish()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.Mo := 0;
        if Evaluate(Row.Mo, 'da Mo Posted') then
            Observer.Observe('Mo_1030.danish', Format(Row.Mo, 0, 9))
        else
            Observer.Observe('Mo_1030.danish', 'false');
        Row.Mo := 0;
        if Evaluate(Row.Mo, 'en Mo Posted') then
            Observer.Observe('Mo_1030.english', Format(Row.Mo, 0, 9))
        else
            Observer.Observe('Mo_1030.english', 'false');
        Row.Mo := 0;
        if Evaluate(Row.Mo, 'Mo Posted') then
            Observer.Observe('Mo_1030.source', Format(Row.Mo, 0, 9))
        else
            Observer.Observe('Mo_1030.source', 'false');
        Row.Mo := 0;
        if Evaluate(Row.Mo, 'Posted') then
            Observer.Observe('Mo_1030.member', Format(Row.Mo, 0, 9))
        else
            Observer.Observe('Mo_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('Mo_1030.danish', 'false');
        Observer.Expect('Mo_1030.english', 'false');
        Observer.Expect('Mo_1030.source', 'false');
        Observer.Expect('Mo_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_MoreEntries_English()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.Mo := 0;
        if Evaluate(Row.Mo, 'da Mo Posted') then
            Observer.Observe('Mo_1033.danish', Format(Row.Mo, 0, 9))
        else
            Observer.Observe('Mo_1033.danish', 'false');
        Row.Mo := 0;
        if Evaluate(Row.Mo, 'en Mo Posted') then
            Observer.Observe('Mo_1033.english', Format(Row.Mo, 0, 9))
        else
            Observer.Observe('Mo_1033.english', 'false');
        Row.Mo := 0;
        if Evaluate(Row.Mo, 'Mo Posted') then
            Observer.Observe('Mo_1033.source', Format(Row.Mo, 0, 9))
        else
            Observer.Observe('Mo_1033.source', 'false');
        Row.Mo := 0;
        if Evaluate(Row.Mo, 'Posted') then
            Observer.Observe('Mo_1033.member', Format(Row.Mo, 0, 9))
        else
            Observer.Observe('Mo_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('Mo_1033.danish', 'false');
        Observer.Expect('Mo_1033.english', 'false');
        Observer.Expect('Mo_1033.source', 'false');
        Observer.Expect('Mo_1033.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_BlankEntry_Danish()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.B := 0;
        if Evaluate(Row.B, 'da B Posted') then
            Observer.Observe('B_1030.danish', Format(Row.B, 0, 9))
        else
            Observer.Observe('B_1030.danish', 'false');
        Row.B := 0;
        if Evaluate(Row.B, 'en B Posted') then
            Observer.Observe('B_1030.english', Format(Row.B, 0, 9))
        else
            Observer.Observe('B_1030.english', 'false');
        Row.B := 0;
        if Evaluate(Row.B, 'B Posted') then
            Observer.Observe('B_1030.source', Format(Row.B, 0, 9))
        else
            Observer.Observe('B_1030.source', 'false');
        Row.B := 0;
        if Evaluate(Row.B, 'Posted') then
            Observer.Observe('B_1030.member', Format(Row.B, 0, 9))
        else
            Observer.Observe('B_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('B_1030.danish', 'false');
        Observer.Expect('B_1030.english', 'false');
        Observer.Expect('B_1030.source', 'false');
        Observer.Expect('B_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_BlankEntry_English()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.B := 0;
        if Evaluate(Row.B, 'da B Posted') then
            Observer.Observe('B_1033.danish', Format(Row.B, 0, 9))
        else
            Observer.Observe('B_1033.danish', 'false');
        Row.B := 0;
        if Evaluate(Row.B, 'en B Posted') then
            Observer.Observe('B_1033.english', Format(Row.B, 0, 9))
        else
            Observer.Observe('B_1033.english', 'false');
        Row.B := 0;
        if Evaluate(Row.B, 'B Posted') then
            Observer.Observe('B_1033.source', Format(Row.B, 0, 9))
        else
            Observer.Observe('B_1033.source', 'false');
        Row.B := 0;
        if Evaluate(Row.B, 'Posted') then
            Observer.Observe('B_1033.member', Format(Row.B, 0, 9))
        else
            Observer.Observe('B_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('B_1033.danish', 'false');
        Observer.Expect('B_1033.english', 'false');
        Observer.Expect('B_1033.source', 'false');
        Observer.Expect('B_1033.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_NoOptionCaption_Danish()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.No := 0;
        if Evaluate(Row.No, 'da No Posted') then
            Observer.Observe('No_1030.danish', Format(Row.No, 0, 9))
        else
            Observer.Observe('No_1030.danish', 'false');
        Row.No := 0;
        if Evaluate(Row.No, 'en No Posted') then
            Observer.Observe('No_1030.english', Format(Row.No, 0, 9))
        else
            Observer.Observe('No_1030.english', 'false');
        Row.No := 0;
        if Evaluate(Row.No, 'No Posted') then
            Observer.Observe('No_1030.source', Format(Row.No, 0, 9))
        else
            Observer.Observe('No_1030.source', 'false');
        Row.No := 0;
        if Evaluate(Row.No, 'Posted') then
            Observer.Observe('No_1030.member', Format(Row.No, 0, 9))
        else
            Observer.Observe('No_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('No_1030.danish', 'false');
        Observer.Expect('No_1030.english', 'false');
        Observer.Expect('No_1030.source', 'false');
        Observer.Expect('No_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_NoOptionCaption_English()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.No := 0;
        if Evaluate(Row.No, 'da No Posted') then
            Observer.Observe('No_1033.danish', Format(Row.No, 0, 9))
        else
            Observer.Observe('No_1033.danish', 'false');
        Row.No := 0;
        if Evaluate(Row.No, 'en No Posted') then
            Observer.Observe('No_1033.english', Format(Row.No, 0, 9))
        else
            Observer.Observe('No_1033.english', 'false');
        Row.No := 0;
        if Evaluate(Row.No, 'No Posted') then
            Observer.Observe('No_1033.source', Format(Row.No, 0, 9))
        else
            Observer.Observe('No_1033.source', 'false');
        Row.No := 0;
        if Evaluate(Row.No, 'Posted') then
            Observer.Observe('No_1033.member', Format(Row.No, 0, 9))
        else
            Observer.Observe('No_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('No_1033.danish', 'false');
        Observer.Expect('No_1033.english', 'false');
        Observer.Expect('No_1033.source', 'false');
        Observer.Expect('No_1033.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_ModifiedOwnApp_Danish()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.Md := 0;
        if Evaluate(Row.Md, 'da MdMod Posted') then
            Observer.Observe('Md_1030.danish', Format(Row.Md, 0, 9))
        else
            Observer.Observe('Md_1030.danish', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'en MdMod Posted') then
            Observer.Observe('Md_1030.english', Format(Row.Md, 0, 9))
        else
            Observer.Observe('Md_1030.english', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'MdMod Posted') then
            Observer.Observe('Md_1030.source', Format(Row.Md, 0, 9))
        else
            Observer.Observe('Md_1030.source', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'Posted') then
            Observer.Observe('Md_1030.member', Format(Row.Md, 0, 9))
        else
            Observer.Observe('Md_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('Md_1030.danish', '1');
        Observer.Expect('Md_1030.english', 'false');
        Observer.Expect('Md_1030.source', 'false');
        Observer.Expect('Md_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_ModifiedOwnApp_English()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.Md := 0;
        if Evaluate(Row.Md, 'da MdMod Posted') then
            Observer.Observe('Md_1033.danish', Format(Row.Md, 0, 9))
        else
            Observer.Observe('Md_1033.danish', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'en MdMod Posted') then
            Observer.Observe('Md_1033.english', Format(Row.Md, 0, 9))
        else
            Observer.Observe('Md_1033.english', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'MdMod Posted') then
            Observer.Observe('Md_1033.source', Format(Row.Md, 0, 9))
        else
            Observer.Observe('Md_1033.source', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'Posted') then
            Observer.Observe('Md_1033.member', Format(Row.Md, 0, 9))
        else
            Observer.Observe('Md_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('Md_1033.danish', 'false');
        Observer.Expect('Md_1033.english', '1');
        Observer.Expect('Md_1033.source', 'false');
        Observer.Expect('Md_1033.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_ExtensionFieldOwnApp_Danish()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.XP := 0;
        if Evaluate(Row.XP, 'da XP Posted') then
            Observer.Observe('XP_1030.danish', Format(Row.XP, 0, 9))
        else
            Observer.Observe('XP_1030.danish', 'false');
        Row.XP := 0;
        if Evaluate(Row.XP, 'en XP Posted') then
            Observer.Observe('XP_1030.english', Format(Row.XP, 0, 9))
        else
            Observer.Observe('XP_1030.english', 'false');
        Row.XP := 0;
        if Evaluate(Row.XP, 'XP Posted') then
            Observer.Observe('XP_1030.source', Format(Row.XP, 0, 9))
        else
            Observer.Observe('XP_1030.source', 'false');
        Row.XP := 0;
        if Evaluate(Row.XP, 'Posted') then
            Observer.Observe('XP_1030.member', Format(Row.XP, 0, 9))
        else
            Observer.Observe('XP_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('XP_1030.danish', '1');
        Observer.Expect('XP_1030.english', 'false');
        Observer.Expect('XP_1030.source', 'false');
        Observer.Expect('XP_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_ExtensionFieldOwnApp_English()
    var
        Row: Record "LT OC Row";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.XP := 0;
        if Evaluate(Row.XP, 'da XP Posted') then
            Observer.Observe('XP_1033.danish', Format(Row.XP, 0, 9))
        else
            Observer.Observe('XP_1033.danish', 'false');
        Row.XP := 0;
        if Evaluate(Row.XP, 'en XP Posted') then
            Observer.Observe('XP_1033.english', Format(Row.XP, 0, 9))
        else
            Observer.Observe('XP_1033.english', 'false');
        Row.XP := 0;
        if Evaluate(Row.XP, 'XP Posted') then
            Observer.Observe('XP_1033.source', Format(Row.XP, 0, 9))
        else
            Observer.Observe('XP_1033.source', 'false');
        Row.XP := 0;
        if Evaluate(Row.XP, 'Posted') then
            Observer.Observe('XP_1033.member', Format(Row.XP, 0, 9))
        else
            Observer.Observe('XP_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('XP_1033.danish', 'false');
        Observer.Expect('XP_1033.english', '1');
        Observer.Expect('XP_1033.source', 'false');
        Observer.Expect('XP_1033.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_OtherAppField_Danish()
    var
        Row: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.P := 0;
        if Evaluate(Row.P, 'da NP Posted') then
            Observer.Observe('NP_1030.danish', Format(Row.P, 0, 9))
        else
            Observer.Observe('NP_1030.danish', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'en NP Posted') then
            Observer.Observe('NP_1030.english', Format(Row.P, 0, 9))
        else
            Observer.Observe('NP_1030.english', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'NP Posted') then
            Observer.Observe('NP_1030.source', Format(Row.P, 0, 9))
        else
            Observer.Observe('NP_1030.source', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'Posted') then
            Observer.Observe('NP_1030.member', Format(Row.P, 0, 9))
        else
            Observer.Observe('NP_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('NP_1030.danish', 'false');
        Observer.Expect('NP_1030.english', 'false');
        Observer.Expect('NP_1030.source', '1');
        Observer.Expect('NP_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_OtherAppField_English()
    var
        Row: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.P := 0;
        if Evaluate(Row.P, 'da NP Posted') then
            Observer.Observe('NP_1033.danish', Format(Row.P, 0, 9))
        else
            Observer.Observe('NP_1033.danish', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'en NP Posted') then
            Observer.Observe('NP_1033.english', Format(Row.P, 0, 9))
        else
            Observer.Observe('NP_1033.english', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'NP Posted') then
            Observer.Observe('NP_1033.source', Format(Row.P, 0, 9))
        else
            Observer.Observe('NP_1033.source', 'false');
        Row.P := 0;
        if Evaluate(Row.P, 'Posted') then
            Observer.Observe('NP_1033.member', Format(Row.P, 0, 9))
        else
            Observer.Observe('NP_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('NP_1033.danish', 'false');
        Observer.Expect('NP_1033.english', 'false');
        Observer.Expect('NP_1033.source', '1');
        Observer.Expect('NP_1033.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_ModifiedByOtherApp_Danish()
    var
        Row: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.Md := 0;
        if Evaluate(Row.Md, 'da NMdMod Posted') then
            Observer.Observe('NMd_1030.danish', Format(Row.Md, 0, 9))
        else
            Observer.Observe('NMd_1030.danish', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'en NMdMod Posted') then
            Observer.Observe('NMd_1030.english', Format(Row.Md, 0, 9))
        else
            Observer.Observe('NMd_1030.english', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'NMdMod Posted') then
            Observer.Observe('NMd_1030.source', Format(Row.Md, 0, 9))
        else
            Observer.Observe('NMd_1030.source', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'Posted') then
            Observer.Observe('NMd_1030.member', Format(Row.Md, 0, 9))
        else
            Observer.Observe('NMd_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('NMd_1030.danish', '1');
        Observer.Expect('NMd_1030.english', 'false');
        Observer.Expect('NMd_1030.source', 'false');
        Observer.Expect('NMd_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_ModifiedByOtherApp_English()
    var
        Row: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.Md := 0;
        if Evaluate(Row.Md, 'da NMdMod Posted') then
            Observer.Observe('NMd_1033.danish', Format(Row.Md, 0, 9))
        else
            Observer.Observe('NMd_1033.danish', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'en NMdMod Posted') then
            Observer.Observe('NMd_1033.english', Format(Row.Md, 0, 9))
        else
            Observer.Observe('NMd_1033.english', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'NMdMod Posted') then
            Observer.Observe('NMd_1033.source', Format(Row.Md, 0, 9))
        else
            Observer.Observe('NMd_1033.source', 'false');
        Row.Md := 0;
        if Evaluate(Row.Md, 'Posted') then
            Observer.Observe('NMd_1033.member', Format(Row.Md, 0, 9))
        else
            Observer.Observe('NMd_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('NMd_1033.danish', 'false');
        Observer.Expect('NMd_1033.english', '1');
        Observer.Expect('NMd_1033.source', 'false');
        Observer.Expect('NMd_1033.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_ExtensionFieldOtherApp_Danish()
    var
        Row: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1030);
        Row.Init();
        Row.YP := 0;
        if Evaluate(Row.YP, 'da YP Posted') then
            Observer.Observe('YP_1030.danish', Format(Row.YP, 0, 9))
        else
            Observer.Observe('YP_1030.danish', 'false');
        Row.YP := 0;
        if Evaluate(Row.YP, 'en YP Posted') then
            Observer.Observe('YP_1030.english', Format(Row.YP, 0, 9))
        else
            Observer.Observe('YP_1030.english', 'false');
        Row.YP := 0;
        if Evaluate(Row.YP, 'YP Posted') then
            Observer.Observe('YP_1030.source', Format(Row.YP, 0, 9))
        else
            Observer.Observe('YP_1030.source', 'false');
        Row.YP := 0;
        if Evaluate(Row.YP, 'Posted') then
            Observer.Observe('YP_1030.member', Format(Row.YP, 0, 9))
        else
            Observer.Observe('YP_1030.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('YP_1030.danish', '1');
        Observer.Expect('YP_1030.english', 'false');
        Observer.Expect('YP_1030.source', 'false');
        Observer.Expect('YP_1030.member', '1');
        Observer.Verify();
    end;

    [Test]
    procedure OptionEvaluate_ExtensionFieldOtherApp_English()
    var
        Row: Record "LT OC Base";
        Original: Integer;
    begin
        Original := GlobalLanguage();
        GlobalLanguage(1033);
        Row.Init();
        Row.YP := 0;
        if Evaluate(Row.YP, 'da YP Posted') then
            Observer.Observe('YP_1033.danish', Format(Row.YP, 0, 9))
        else
            Observer.Observe('YP_1033.danish', 'false');
        Row.YP := 0;
        if Evaluate(Row.YP, 'en YP Posted') then
            Observer.Observe('YP_1033.english', Format(Row.YP, 0, 9))
        else
            Observer.Observe('YP_1033.english', 'false');
        Row.YP := 0;
        if Evaluate(Row.YP, 'YP Posted') then
            Observer.Observe('YP_1033.source', Format(Row.YP, 0, 9))
        else
            Observer.Observe('YP_1033.source', 'false');
        Row.YP := 0;
        if Evaluate(Row.YP, 'Posted') then
            Observer.Observe('YP_1033.member', Format(Row.YP, 0, 9))
        else
            Observer.Observe('YP_1033.member', 'false');
        GlobalLanguage(Original);
        Observer.Expect('YP_1033.danish', 'false');
        Observer.Expect('YP_1033.english', '1');
        Observer.Expect('YP_1033.source', 'false');
        Observer.Expect('YP_1033.member', '1');
        Observer.Verify();
    end;
}
