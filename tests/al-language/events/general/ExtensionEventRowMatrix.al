// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: cross-app fixture B (the extension app) pages, table, report, their extensions, page extensions of Base
//   Application pages 9022, 342 and 1440, and the subscriber codeunits XB EVR3Plain, Single, Manual and ManualSingle
// Probe (al-runner issue 8557): the Event Subscription row, and whether the subscriber fires, for events an extension object
//   declares, per publisher (RoleCenter, ConfirmationDialog, HeadlinePart, Card, List, Document, ListPart, table,
//   ProcessingOnly report, and three Base Application pages), per subscriber codeunit (plain, SingleInstance, manual,
//   manual and SingleInstance), per Skip flag pair and per event kind (integration, business).
// Cell text: codeunit.publisher_flags=(f fired | s silent)(S Static-Automatic | M Manual)(Active Manual Instances). Flags are
//   SkipOnMissingLicense, SkipOnMissingPermission; Biz is a BusinessEvent with both false. Plain (P), Single (S), Manual (M),
//   manual and SingleInstance (MS). A row whose Event Type, Publisher Object Type or ID, Published Function, Active, Error
//   Information or app is not the publisher's would add `!{...}` with those columns. B is read with the manual codeunits
//   bound, U after unbinding (manual rows only).
// Results: observed on BC 28.5 in a run of a standalone copy of these objects, test codeunit and publishers in one app.
// Not measured: a subscriber in an app other than the extension's (third app, friend, the base object's test app) for these
//   publishers, a report extension of another app's report, a tableextension of another app's table, internal and protected
//   business events, a subscriber with fewer parameters.
// BC versions: 27, 28, 29

codeunit 60355 "EVT EVR Row Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Cell(Cu: Integer; CuTag: Text; Fn: Text; Kind: Integer; Id: Integer; Pub: Text; Log: Text): Text
    var
        Sub: Record "Event Subscription";
        Fired: Text;
        EventType: Text;
        Published: Text;
        Short: Text;
    begin
        if not Sub.Get(Cu, Fn) then
            exit('');
        Fired := 's';
        if ('|' + Log).Contains('|' + CuTag + '.' + Fn + '|') then
            Fired := 'f';
        EventType := 'Integration';
        Published := Pub;
        if Fn.EndsWith('_Biz') then begin
            EventType := 'Business';
            Published := 'OnBiz';
        end;
        Short := CuTag + '.' + Fn + '=' + Fired + Format(Sub."Subscriber Instance").Substring(1, 1) + Format(Sub."Active Manual Instances") + ';';
        if (Format(Sub."Event Type") <> EventType) or (Sub."Publisher Object Type" <> Kind) or (Sub."Publisher Object ID" <> Id) or
           (Sub."Published Function" <> Published) or (not Sub.Active) or (Sub."Error Information" <> '') or (Sub."Originating App Name" <> 'AL Language XApp B')
        then
            Short += StrSubstNo('!{%1,%2,%3,%4,%5,%6,%7}', Sub."Event Type", Sub."Publisher Object Type", Sub."Publisher Object ID",
                Sub."Published Function", Sub.Active, Sub."Error Information", Sub."Originating App Name");
        exit(Short);
    end;

    local procedure Cells(Prefix: Text; Kind: Integer; Id: Integer; Pub: Text; Log: Text; ManualOnly: Boolean) Result: Text
    var
        Suffix: Text;
    begin
        foreach Suffix in 'FF,TF,FT,TT,Biz'.Split(',') do begin
            if not ManualOnly then begin
                Result += Cell(Codeunit::"XB EVR3Plain", 'P', Prefix + '_' + Suffix, Kind, Id, Pub, Log);
                Result += Cell(Codeunit::"XB EVR3Single", 'S', Prefix + '_' + Suffix, Kind, Id, Pub, Log);
            end;
            Result += Cell(Codeunit::"XB EVR3Manual", 'M', Prefix + '_' + Suffix, Kind, Id, Pub, Log);
            Result += Cell(Codeunit::"XB EVR3ManualSingle", 'MS', Prefix + '_' + Suffix, Kind, Id, Pub, Log);
        end;
    end;

    local procedure PageKind(): Integer
    var
        Sub: Record "Event Subscription";
    begin
        exit(Sub."Publisher Object Type"::Page);
    end;

    [Test]
    procedure EventRowMatrix_RoleCenter()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        P: Page "XB EVR3RC";
        Log: Text;
        Bound: Text;
    begin
        // [GIVEN] the manual subscriber codeunits bound
        BindSubscription(M);
        BindSubscription(MS);
        // [WHEN] the page extension raises its events
        P.RaiseAll(Log);
        Bound := Cells('RC', PageKind(), Page::"XB EVR3RC", 'OnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        P.RaiseAll(Log);
        // [THEN] every row and whether its subscriber fired
        Assert.AreEqual('M.RC_FF=fM1;MS.RC_FF=fM1;P.RC_TF=fS0;S.RC_TF=fS0;M.RC_TF=fM1;MS.RC_TF=fM1;P.RC_FT=fS0;S.RC_FT=fS0;M.RC_FT=fM1;MS.RC_FT=fM1;P.RC_TT=fS0;S.RC_TT=fS0;M.RC_TT=fM1;MS.RC_TT=fM1;P.RC_Biz=fS0;S.RC_Biz=fS0;M.RC_Biz=fM1;MS.RC_Biz=fM1;',
            Bound, 'bound');
        Assert.AreEqual('M.RC_FF=sM0;MS.RC_FF=sM0;M.RC_TF=sM0;MS.RC_TF=sM0;M.RC_FT=sM0;MS.RC_FT=sM0;M.RC_TT=sM0;MS.RC_TT=sM0;M.RC_Biz=sM0;MS.RC_Biz=sM0;',
            Cells('RC', PageKind(), Page::"XB EVR3RC", 'OnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_ConfirmationDialog()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        P: Page "XB EVR3CD";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        BindSubscription(MS);
        P.RaiseAll(Log);
        Bound := Cells('CD', PageKind(), Page::"XB EVR3CD", 'OnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        P.RaiseAll(Log);
        Assert.AreEqual('M.CD_FF=fM1;MS.CD_FF=fM1;P.CD_TF=fS0;S.CD_TF=fS0;M.CD_TF=fM1;MS.CD_TF=fM1;P.CD_FT=fS0;S.CD_FT=fS0;M.CD_FT=fM1;MS.CD_FT=fM1;P.CD_TT=fS0;S.CD_TT=fS0;M.CD_TT=fM1;MS.CD_TT=fM1;P.CD_Biz=fS0;S.CD_Biz=fS0;M.CD_Biz=fM1;MS.CD_Biz=fM1;',
            Bound, 'bound');
        Assert.AreEqual('M.CD_FF=sM0;MS.CD_FF=sM0;M.CD_TF=sM0;MS.CD_TF=sM0;M.CD_FT=sM0;MS.CD_FT=sM0;M.CD_TT=sM0;MS.CD_TT=sM0;M.CD_Biz=sM0;MS.CD_Biz=sM0;',
            Cells('CD', PageKind(), Page::"XB EVR3CD", 'OnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_HeadlinePart()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        P: Page "XB EVR3HP";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        BindSubscription(MS);
        P.RaiseAll(Log);
        Bound := Cells('HP', PageKind(), Page::"XB EVR3HP", 'OnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        P.RaiseAll(Log);
        Assert.AreEqual('M.HP_FF=fM1;MS.HP_FF=fM1;P.HP_TF=fS0;S.HP_TF=fS0;M.HP_TF=fM1;MS.HP_TF=fM1;P.HP_FT=fS0;S.HP_FT=fS0;M.HP_FT=fM1;MS.HP_FT=fM1;P.HP_TT=fS0;S.HP_TT=fS0;M.HP_TT=fM1;MS.HP_TT=fM1;P.HP_Biz=fS0;S.HP_Biz=fS0;M.HP_Biz=fM1;MS.HP_Biz=fM1;',
            Bound, 'bound');
        Assert.AreEqual('M.HP_FF=sM0;MS.HP_FF=sM0;M.HP_TF=sM0;MS.HP_TF=sM0;M.HP_FT=sM0;MS.HP_FT=sM0;M.HP_TT=sM0;MS.HP_TT=sM0;M.HP_Biz=sM0;MS.HP_Biz=sM0;',
            Cells('HP', PageKind(), Page::"XB EVR3HP", 'OnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_Card()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        P: Page "XB EVR3Card";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        BindSubscription(MS);
        P.RaiseAll(Log);
        Bound := Cells('Card', PageKind(), Page::"XB EVR3Card", 'OnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        P.RaiseAll(Log);
        Assert.AreEqual('M.Card_FF=fM1;MS.Card_FF=fM1;M.Card_TF=fM1;M.Card_FT=fM1;M.Card_TT=fM1;', Bound, 'bound');
        Assert.AreEqual('M.Card_FF=sM0;MS.Card_FF=sM0;M.Card_TF=sM0;M.Card_FT=sM0;M.Card_TT=sM0;',
            Cells('Card', PageKind(), Page::"XB EVR3Card", 'OnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_List()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        P: Page "XB EVR3List";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        BindSubscription(MS);
        P.RaiseAll(Log);
        Bound := Cells('List', PageKind(), Page::"XB EVR3List", 'OnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        P.RaiseAll(Log);
        Assert.AreEqual('M.List_FF=fM1;MS.List_FF=fM1;M.List_TF=fM1;M.List_FT=fM1;M.List_TT=fM1;', Bound, 'bound');
        Assert.AreEqual('M.List_FF=sM0;MS.List_FF=sM0;M.List_TF=sM0;M.List_FT=sM0;M.List_TT=sM0;',
            Cells('List', PageKind(), Page::"XB EVR3List", 'OnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_Document()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        P: Page "XB EVR3Doc";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        BindSubscription(MS);
        P.RaiseAll(Log);
        Bound := Cells('Doc', PageKind(), Page::"XB EVR3Doc", 'OnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        P.RaiseAll(Log);
        Assert.AreEqual('M.Doc_FF=fM1;MS.Doc_FF=fM1;M.Doc_TF=fM1;M.Doc_FT=fM1;M.Doc_TT=fM1;P.Doc_Biz=fS0;S.Doc_Biz=fS0;M.Doc_Biz=fM1;MS.Doc_Biz=fM1;', Bound, 'bound');
        Assert.AreEqual('M.Doc_FF=sM0;MS.Doc_FF=sM0;M.Doc_TF=sM0;M.Doc_FT=sM0;M.Doc_TT=sM0;M.Doc_Biz=sM0;MS.Doc_Biz=sM0;',
            Cells('Doc', PageKind(), Page::"XB EVR3Doc", 'OnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_ListPart()
    var
        M: Codeunit "XB EVR3Manual";
        P: Page "XB EVR3Part";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        P.RaiseAll(Log);
        Bound := Cells('Part', PageKind(), Page::"XB EVR3Part", 'OnPublic', Log, false);
        UnbindSubscription(M);
        Log := '';
        P.RaiseAll(Log);
        Assert.AreEqual('M.Part_FF=fM1;M.Part_TF=fM1;M.Part_FT=fM1;M.Part_TT=fM1;', Bound, 'bound');
        Assert.AreEqual('M.Part_FF=sM0;M.Part_TF=sM0;M.Part_FT=sM0;M.Part_TT=sM0;',
            Cells('Part', PageKind(), Page::"XB EVR3Part", 'OnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_Table()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        Sub: Record "Event Subscription";
        R: Record "XB EVR3Tab";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        BindSubscription(MS);
        R.RaiseAll(Log);
        Bound := Cells('Tab', Sub."Publisher Object Type"::Table, Database::"XB EVR3Tab", 'OnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        R.RaiseAll(Log);
        Assert.AreEqual('M.Tab_FF=fM1;MS.Tab_FF=fM1;M.Tab_TF=fM1;M.Tab_FT=fM1;M.Tab_TT=fM1;', Bound, 'bound');
        Assert.AreEqual('M.Tab_FF=sM0;MS.Tab_FF=sM0;M.Tab_TF=sM0;M.Tab_FT=sM0;M.Tab_TT=sM0;',
            Cells('Tab', Sub."Publisher Object Type"::Table, Database::"XB EVR3Tab", 'OnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_ProcessingOnlyReport()
    var
        M: Codeunit "XB EVR3Manual";
        Sub: Record "Event Subscription";
        R: Report "XB EVR3Rep";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        R.RaiseAll(Log);
        Bound := Cells('Rep', Sub."Publisher Object Type"::Report, Report::"XB EVR3Rep", 'OnPublic', Log, false);
        UnbindSubscription(M);
        Log := '';
        R.RaiseAll(Log);
        Assert.AreEqual('M.Rep_FF=fM1;M.Rep_TF=fM1;M.Rep_FT=fM1;M.Rep_TT=fM1;', Bound, 'bound');
        Assert.AreEqual('M.Rep_FF=sM0;M.Rep_TF=sM0;M.Rep_FT=sM0;M.Rep_TT=sM0;',
            Cells('Rep', Sub."Publisher Object Type"::Report, Report::"XB EVR3Rep", 'OnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_BaseAppRoleCenter()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        P: Page "Business Manager Role Center";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        BindSubscription(MS);
        P.PrbRaiseAll(Log);
        Bound := Cells('XRC', PageKind(), Page::"Business Manager Role Center", 'PrbOnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        P.PrbRaiseAll(Log);
        Assert.AreEqual('P.XRC_FF=fS0;S.XRC_FF=fS0;M.XRC_FF=fM1;MS.XRC_FF=fM1;', Bound, 'bound');
        Assert.AreEqual('M.XRC_FF=sM0;MS.XRC_FF=sM0;',
            Cells('XRC', PageKind(), Page::"Business Manager Role Center", 'PrbOnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_BaseAppConfirmationDialog()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        P: Page "Check Availability";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        BindSubscription(MS);
        P.PrbRaiseAll(Log);
        Bound := Cells('XCD', PageKind(), Page::"Check Availability", 'PrbOnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        P.PrbRaiseAll(Log);
        Assert.AreEqual('P.XCD_FF=fS0;S.XCD_FF=fS0;M.XCD_FF=fM1;MS.XCD_FF=fM1;', Bound, 'bound');
        Assert.AreEqual('M.XCD_FF=sM0;MS.XCD_FF=sM0;',
            Cells('XCD', PageKind(), Page::"Check Availability", 'PrbOnPublic', Log, true), 'unbound');
    end;

    [Test]
    procedure EventRowMatrix_BaseAppHeadlinePart()
    var
        M: Codeunit "XB EVR3Manual";
        MS: Codeunit "XB EVR3ManualSingle";
        P: Page "Headline RC Business Manager";
        Log: Text;
        Bound: Text;
    begin
        BindSubscription(M);
        BindSubscription(MS);
        P.PrbRaiseAll(Log);
        Bound := Cells('XHP', PageKind(), Page::"Headline RC Business Manager", 'PrbOnPublic', Log, false);
        UnbindSubscription(M);
        UnbindSubscription(MS);
        Log := '';
        P.PrbRaiseAll(Log);
        Assert.AreEqual('P.XHP_FF=fS0;S.XHP_FF=fS0;M.XHP_FF=fM1;MS.XHP_FF=fM1;', Bound, 'bound');
        Assert.AreEqual('M.XHP_FF=sM0;MS.XHP_FF=sM0;',
            Cells('XHP', PageKind(), Page::"Headline RC Business Manager", 'PrbOnPublic', Log, true), 'unbound');
    end;
}
