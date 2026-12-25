// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
//
// The request page of a report with a source table: what runs when OK or Cancel closes it after SetValue on a field of the row, and
// what an error of that code does. Cells: the code that raises (table OnModify, OnModifyRecord, OnValidate, OnBeforeModify and
// OnAfterModify subscriber, OnGlobalModify, OnDatabaseModify; with OnValidate armed, OK does not run it again), temporary and database row, value changed once, changed and set back,
// untouched; OK and Cancel; Run, RunModal and RunRequestPage; no error armed.
// Facts: with no open write transaction before Report.Run, the error of the save code is not raised to the caller. Invoke()
// returns, GetLastErrorText holds the error, OnQueryClosePage and OnClosePage run and the page closes. With an uncommitted write
// the transaction stops: Db_ErrorInOnModify_Uncommitted_OK in RequestPageRowSaveValues.al.
//
// Probe: written against a local BC 28.5 service tier; every literal asserted is what that tier produced.
// BC versions: 27, 28, 29 (measured on 28.5 only)
// local object: the trigger, subscriber and page shapes are under test, and the tests commit

codeunit 84300 "REP RqErr Log"
{
    SingleInstance = true;
    var
        T: Text;
        A: Text;

    procedure Add(Line: Text) begin T += Line + '; '; end;
    procedure Take() R: Text begin R := T; T := ''; end;
    procedure Arm(S: Text) begin A := S; end;
    procedure Fire(S: Text)
    begin
        if A = S then begin
            T += 'fire; ';
            Error('%1 stops', S);
        end;
    end;
}

table 84341 "REP RqErr Row Tbl"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnModify()
    var
        Log: Codeunit "REP RqErr Log";
    begin
        Log.Add('tM ' + Rec.Name + ' was ' + xRec.Name);
        Log.Fire('Tbl');
    end;
}

report 84300 "REP RqErr Req Tbl"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Tbl";
        
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

report 84301 "REP RqErr Req Tbl T"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Tbl";
        SourceTableTemporary = true;
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert();
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

table 84342 "REP RqErr Row Page"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 84302 "REP RqErr Req Page"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Page";
        
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('pM ' + Rec.Name);
            Log.Fire('Page');
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

report 84303 "REP RqErr Req Page T"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Page";
        SourceTableTemporary = true;
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert();
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('pM ' + Rec.Name);
            Log.Fire('Page');
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

table 84343 "REP RqErr Row Val"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "REP RqErr Log";
            begin
                Log.Add('val ' + Rec.Name);
                Log.Fire('Val');
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnModify()
    var
        Log: Codeunit "REP RqErr Log";
    begin
        Log.Add('tM ' + Rec.Name + ' was ' + xRec.Name);
    end;
}

report 84304 "REP RqErr Req Val"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Val";
        
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

table 84344 "REP RqErr Row Bef"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 84305 "REP RqErr Req Bef"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Bef";
        
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

report 84306 "REP RqErr Req Bef T"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Bef";
        SourceTableTemporary = true;
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert();
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

table 84345 "REP RqErr Row Aft"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 84307 "REP RqErr Req Aft"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Aft";
        
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

report 84308 "REP RqErr Req Aft T"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Aft";
        SourceTableTemporary = true;
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert();
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

table 84346 "REP RqErr Row Glob"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 84309 "REP RqErr Req Glob"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Glob";
        
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

table 84347 "REP RqErr Row Dbt"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 84310 "REP RqErr Req Dbt"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqErr Row Dbt";
        
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('qcp ' + Rec.Name);
            exit(true);
        end;

        trigger OnClosePage()
        var
            Log: Codeunit "REP RqErr Log";
        begin
            Log.Add('ocp ' + Rec.Name);
        end;
    }
}

codeunit 84301 "REP RqErr Subs"
{
    var
        Log: Codeunit "REP RqErr Log";

    [EventSubscriber(ObjectType::Table, Database::"REP RqErr Row Bef", 'OnBeforeModifyEvent', '', false, false)]
    local procedure OnBef(var Rec: Record "REP RqErr Row Bef"; var xRec: Record "REP RqErr Row Bef"; RunTrigger: Boolean)
    begin
        Log.Add('Bef ' + Rec.Name + ' was ' + xRec.Name + ' ' + Format(RunTrigger));
        Log.Fire('Bef');
    end;

    [EventSubscriber(ObjectType::Table, Database::"REP RqErr Row Aft", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAft(var Rec: Record "REP RqErr Row Aft"; var xRec: Record "REP RqErr Row Aft"; RunTrigger: Boolean)
    begin
        Log.Add('Aft ' + Rec.Name + ' was ' + xRec.Name + ' ' + Format(RunTrigger));
        Log.Fire('Aft');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetGlobalTableTriggerMask', '', false, false)]
    local procedure Mask(TableId: Integer; var TableTriggerMask: Integer)
    begin
        if TableId in [Database::"REP RqErr Row Glob", Database::"REP RqErr Row Dbt"] then
            TableTriggerMask := 15;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Db(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"REP RqErr Row Dbt" then
            OnDatabaseModify := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalModify', '', false, false)]
    local procedure GM(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        if RecRef.Number() <> Database::"REP RqErr Row Glob" then
            exit;
        Log.Add('GM ' + Format(RecRef.Field(2).Value()) + ' was ' + Format(xRecRef.Field(2).Value()));
        Log.Fire('Glob');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure DM(RecRef: RecordRef)
    begin
        if RecRef.Number() <> Database::"REP RqErr Row Dbt" then
            exit;
        Log.Add('DM ' + Format(RecRef.Field(2).Value()));
        Log.Fire('Dbt');
    end;
}

codeunit 84302 "REP RqErr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REP RqErr Log";

    [Test]
    [HandlerFunctions('HC01')]
    procedure TableOnModify_Db_SetOnce_OK()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Tbl");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; tM typed was one; fire; qcp typed; ocp typed; invoked err=Tbl stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'TableOnModify_Db_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HC02')]
    procedure TableOnModify_Db_SetBack_OK()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Tbl");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; tM one was one; fire; qcp one; ocp one; invoked err=Tbl stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'TableOnModify_Db_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HC03')]
    procedure TableOnModify_Db_SetBack_Cancel()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Tbl");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; tM one was one; fire; qcp one; ocp one; invoked err=Tbl stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'TableOnModify_Db_SetBack_Cancel');
    end;

    [Test]
    [HandlerFunctions('HC04')]
    procedure TableOnModify_Db_Untouched_OK()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Tbl");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; qcp one; ocp one; invoked err=; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'TableOnModify_Db_Untouched_OK');
    end;

    [Test]
    [HandlerFunctions('HC05')]
    procedure TableOnModify_Db_SetOnce_Cancel()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Tbl");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; tM typed was one; fire; qcp one; ocp one; invoked err=Tbl stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'TableOnModify_Db_SetOnce_Cancel');
    end;

    [Test]
    [HandlerFunctions('HC06')]
    procedure TableOnModify_Temp_SetBack_OK()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Tbl T");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; tM one was one; fire; qcp one; ocp one; invoked err=Tbl stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'TableOnModify_Temp_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HC07')]
    procedure TableOnModify_Temp_SetOnce_OK()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Tbl T");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; tM typed was one; fire; qcp typed; ocp typed; invoked err=Tbl stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'TableOnModify_Temp_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HC08')]
    procedure TableOnModify_Db_SetBack_OK_RunModal()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.RunModal(Report::"REP RqErr Req Tbl");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; tM one was one; fire; qcp one; ocp one; invoked err=Tbl stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'TableOnModify_Db_SetBack_OK_RunModal');
    end;

    [Test]
    [HandlerFunctions('HC09')]
    procedure TableOnModify_Db_SetBack_OK_RunRequestPage()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Log.Add('params=' + Format(StrLen(Report.RunRequestPage(Report::"REP RqErr Req Tbl")) > 0));
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; tM one was one; fire; qcp one; ocp one; invoked err=Tbl stops; closed=The TestPage is not open.; params=Yes; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'TableOnModify_Db_SetBack_OK_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HC10')]
    procedure OnModifyRecord_Db_SetBack_OK()
    var
        R: Record "REP RqErr Row Page";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Page");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; pM one; fire; qcp one; ocp one; invoked err=Page stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnModifyRecord_Db_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HC11')]
    procedure OnModifyRecord_Db_SetOnce_OK()
    var
        R: Record "REP RqErr Row Page";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Page");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; pM typed; fire; qcp typed; ocp typed; invoked err=Page stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnModifyRecord_Db_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HC12')]
    procedure OnModifyRecord_Temp_SetBack_Cancel()
    var
        R: Record "REP RqErr Row Page";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Page T");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; pM one; fire; qcp one; ocp one; invoked err=Page stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnModifyRecord_Temp_SetBack_Cancel');
    end;

    [Test]
    [HandlerFunctions('HC13')]
    procedure OnValidate_Db_SetBack_OK()
    var
        R: Record "REP RqErr Row Val";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Val");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; val typed; val one; set; tM one was one; qcp one; ocp one; invoked err=; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnValidate_Db_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HC14')]
    procedure OnBeforeModifyEvent_Db_SetBack_OK()
    var
        R: Record "REP RqErr Row Bef";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Bef");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; Bef one was one Yes; fire; qcp one; ocp one; invoked err=Bef stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnBeforeModifyEvent_Db_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HC15')]
    procedure OnBeforeModifyEvent_Temp_SetBack_OK_RunModal()
    var
        R: Record "REP RqErr Row Bef";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.RunModal(Report::"REP RqErr Req Bef T");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; Bef one was one Yes; fire; qcp one; ocp one; invoked err=Bef stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnBeforeModifyEvent_Temp_SetBack_OK_RunModal');
    end;

    [Test]
    [HandlerFunctions('HC16')]
    procedure OnAfterModifyEvent_Db_SetBack_OK()
    var
        R: Record "REP RqErr Row Aft";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Aft");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; Aft one was one Yes; fire; qcp one; ocp one; invoked err=Aft stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnAfterModifyEvent_Db_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HC17')]
    procedure OnAfterModifyEvent_Db_SetOnce_Cancel()
    var
        R: Record "REP RqErr Row Aft";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Aft");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; Aft typed was one Yes; fire; qcp one; ocp one; invoked err=Aft stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnAfterModifyEvent_Db_SetOnce_Cancel');
    end;

    [Test]
    [HandlerFunctions('HC18')]
    procedure OnGlobalModify_Db_SetBack_OK()
    var
        R: Record "REP RqErr Row Glob";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Glob");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; GM one was one; fire; qcp one; ocp one; invoked err=Glob stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnGlobalModify_Db_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HC19')]
    procedure OnGlobalModify_Db_SetOnce_OK()
    var
        R: Record "REP RqErr Row Glob";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Glob");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; GM typed was one; fire; qcp typed; ocp typed; invoked err=Glob stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnGlobalModify_Db_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HC20')]
    procedure OnGlobalModify_Db_SetBack_Cancel_RunModal()
    var
        R: Record "REP RqErr Row Glob";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.RunModal(Report::"REP RqErr Req Glob");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; GM one was one; fire; qcp one; ocp one; invoked err=Glob stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnGlobalModify_Db_SetBack_Cancel_RunModal');
    end;

    [Test]
    [HandlerFunctions('HC21')]
    procedure OnDatabaseModify_Db_SetBack_OK()
    var
        R: Record "REP RqErr Row Dbt";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Dbt");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; DM one; fire; qcp one; ocp one; invoked err=Dbt stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnDatabaseModify_Db_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HC22')]
    procedure OnDatabaseModify_Db_SetOnce_OK()
    var
        R: Record "REP RqErr Row Dbt";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Dbt");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; DM typed; fire; qcp typed; ocp typed; invoked err=Dbt stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnDatabaseModify_Db_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HC23')]
    procedure OnModifyRecord_Db_SetBack_Cancel_RunRequestPage()
    var
        R: Record "REP RqErr Row Page";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Log.Add('params=' + Format(StrLen(Report.RunRequestPage(Report::"REP RqErr Req Page")) > 0));
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; pM one; fire; qcp one; ocp one; invoked err=Page stops; closed=The TestPage is not open.; params=No; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnModifyRecord_Db_SetBack_Cancel_RunRequestPage');
    end;

    [Test]
    [HandlerFunctions('HC24')]
    procedure OnAfterModifyEvent_Temp_SetOnce_OK()
    var
        R: Record "REP RqErr Row Aft";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Aft T");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; Aft typed was one Yes; fire; qcp typed; ocp typed; invoked err=Aft stops; closed=The TestPage is not open.; back err=The TestPage is not open.; row one; last=no-error; rows 1/one ', S, 'OnAfterModifyEvent_Temp_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HC25')]
    procedure TableOnModify_Db_SetOnce_OK_NoError()
    var
        R: Record "REP RqErr Row Tbl";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Tbl");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; tM typed was one; qcp typed; ocp typed; invoked err=; closed=The TestPage is not open.; back err=The TestPage is not open.; row typed; last=no-error; rows 1/typed ', S, 'TableOnModify_Db_SetOnce_OK_NoError');
    end;

    [Test]
    [HandlerFunctions('HC26')]
    procedure OnGlobalModify_Db_SetOnce_OK_NoError()
    var
        R: Record "REP RqErr Row Glob";
        S: Text;
    begin
        Log.Arm('');
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqErr Req Glob");
            Log.Add('back err=' + GetLastErrorText());
            R.Get(1);
            Log.Add('row ' + R.Name);
            Error('no-error');
        end;
        Log.Arm('');
        S := Log.Take();
        S += 'last=' + GetLastErrorText() + '; rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + ' '; until R.Next() = 0;
        Assert.AreEqual('h; set; GM typed was one; qcp typed; ocp typed; invoked err=; closed=The TestPage is not open.; back err=The TestPage is not open.; row typed; last=no-error; rows 1/typed ', S, 'OnGlobalModify_Db_SetOnce_OK_NoError');
    end;

    [RequestPageHandler]
    procedure HC01(var P: TestRequestPage "REP RqErr Req Tbl")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('Tbl');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC01(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC01(var P: TestRequestPage "REP RqErr Req Tbl"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC02(var P: TestRequestPage "REP RqErr Req Tbl")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Tbl');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC02(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC02(var P: TestRequestPage "REP RqErr Req Tbl"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC03(var P: TestRequestPage "REP RqErr Req Tbl")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Tbl');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC03(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC03(var P: TestRequestPage "REP RqErr Req Tbl"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC04(var P: TestRequestPage "REP RqErr Req Tbl")
    var
        N: Integer;
    begin
        Log.Add('h');
        Log.Add('set');
        Log.Arm('Tbl');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC04(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC04(var P: TestRequestPage "REP RqErr Req Tbl"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC05(var P: TestRequestPage "REP RqErr Req Tbl")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('Tbl');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC05(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC05(var P: TestRequestPage "REP RqErr Req Tbl"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC06(var P: TestRequestPage "REP RqErr Req Tbl T")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Tbl');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC06(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC06(var P: TestRequestPage "REP RqErr Req Tbl T"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC07(var P: TestRequestPage "REP RqErr Req Tbl T")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('Tbl');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC07(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC07(var P: TestRequestPage "REP RqErr Req Tbl T"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC08(var P: TestRequestPage "REP RqErr Req Tbl")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Tbl');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC08(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC08(var P: TestRequestPage "REP RqErr Req Tbl"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC09(var P: TestRequestPage "REP RqErr Req Tbl")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Tbl');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC09(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC09(var P: TestRequestPage "REP RqErr Req Tbl"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC10(var P: TestRequestPage "REP RqErr Req Page")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Page');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC10(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC10(var P: TestRequestPage "REP RqErr Req Page"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC11(var P: TestRequestPage "REP RqErr Req Page")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('Page');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC11(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC11(var P: TestRequestPage "REP RqErr Req Page"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC12(var P: TestRequestPage "REP RqErr Req Page T")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Page');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC12(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC12(var P: TestRequestPage "REP RqErr Req Page T"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC13(var P: TestRequestPage "REP RqErr Req Val")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Val');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC13(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC13(var P: TestRequestPage "REP RqErr Req Val"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC14(var P: TestRequestPage "REP RqErr Req Bef")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Bef');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC14(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC14(var P: TestRequestPage "REP RqErr Req Bef"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC15(var P: TestRequestPage "REP RqErr Req Bef T")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Bef');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC15(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC15(var P: TestRequestPage "REP RqErr Req Bef T"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC16(var P: TestRequestPage "REP RqErr Req Aft")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Aft');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC16(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC16(var P: TestRequestPage "REP RqErr Req Aft"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC17(var P: TestRequestPage "REP RqErr Req Aft")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('Aft');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC17(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC17(var P: TestRequestPage "REP RqErr Req Aft"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC18(var P: TestRequestPage "REP RqErr Req Glob")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Glob');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC18(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC18(var P: TestRequestPage "REP RqErr Req Glob"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC19(var P: TestRequestPage "REP RqErr Req Glob")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('Glob');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC19(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC19(var P: TestRequestPage "REP RqErr Req Glob"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC20(var P: TestRequestPage "REP RqErr Req Glob")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Glob');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC20(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC20(var P: TestRequestPage "REP RqErr Req Glob"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC21(var P: TestRequestPage "REP RqErr Req Dbt")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Dbt');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC21(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC21(var P: TestRequestPage "REP RqErr Req Dbt"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC22(var P: TestRequestPage "REP RqErr Req Dbt")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('Dbt');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC22(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC22(var P: TestRequestPage "REP RqErr Req Dbt"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC23(var P: TestRequestPage "REP RqErr Req Page")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm('Page');
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC23(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC23(var P: TestRequestPage "REP RqErr Req Page"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC24(var P: TestRequestPage "REP RqErr Req Aft T")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('Aft');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC24(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC24(var P: TestRequestPage "REP RqErr Req Aft T"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC25(var P: TestRequestPage "REP RqErr Req Tbl")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC25(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC25(var P: TestRequestPage "REP RqErr Req Tbl"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;

    [RequestPageHandler]
    procedure HC26(var P: TestRequestPage "REP RqErr Req Glob")
    var
        N: Integer;
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm('');
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
        if TryCountC26(P, N) then
            Log.Add('verr=' + Format(N))
        else
            Log.Add('closed=' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryCountC26(var P: TestRequestPage "REP RqErr Req Glob"; var N: Integer)
    begin
        N := P.ValidationErrorCount();
    end;
}
