// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
//
// The request page of a report with a source table: which SetValue calls make OK or Cancel write the row, and what the row holds after.
// Cells: same value, set back, set once, insert-only table, an edit made by code after navigation, Modify inside OnModifyRecord,
// errors in OnModifyRecord, OnModify and an OnAfterModify subscriber, an uncommitted write before Report.Run.
// Facts: SetValue with the value the field already has runs no code. A value changed and set back runs the modify code.
//
// Probe: written against a local BC 28.5 service tier; every literal asserted is what that tier produced.
// BC versions: 27, 28, 29 (measured on 28.5 only)
// local object: the trigger, subscriber and page shapes are under test, and the tests commit

codeunit 84303 "REP RqVal Log"
{
    SingleInstance = true;
    var
        T: Text;
        A: Boolean;

    procedure Add(Line: Text) begin T += Line + '; '; end;
    procedure Take() R: Text begin R := T; T := ''; end;
    procedure Arm(B: Boolean) begin A := B; end;
    procedure Fire()
    begin
        if A then begin
            T += 'fire; ';
            Error('page refuses');
        end;
    end;
}

table 84348 "REP RqVal Row No"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 84349 "REP RqVal Row Code"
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
        Log: Codeunit "REP RqVal Log";
    begin
        Log.Add('tM ' + Format(Rec.Id) + ' ' + Rec.Name + ' was ' + xRec.Name);
    end;
}

table 84350 "REP RqVal Row Ins"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInsert()
    var
        Log: Codeunit "REP RqVal Log";
    begin
        Log.Add('tI ' + Rec.Name);
    end;
}

table 84351 "REP RqVal Row Boom"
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
        Other: Record "REP RqVal Row Oth";
        Log: Codeunit "REP RqVal Log";
    begin
        Log.Add('tM ' + Rec.Name);
        Other.Id := 9; Other.Name := 'by trigger'; Other.Insert();
        Log.Fire();
    end;
}

table 84352 "REP RqVal Row Aft"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 84353 "REP RqVal Row Oth"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 84311 "REP RqVal Req MT"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row No";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqVal Log";
        begin
            Log.Add('pM ' + Rec.Name);
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row No" temporary;
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84312 "REP RqVal Req TC"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row Code";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row Code" temporary;
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84313 "REP RqVal Req DC"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row Code";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row Code";
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84314 "REP RqVal Req ID"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row Ins";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row Ins";
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84315 "REP RqVal Req IT"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row Ins";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row Ins" temporary;
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84316 "REP RqVal Req PD"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row No";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row No";
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84317 "REP RqVal Req VT"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row Code";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := 'code';
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row Code" temporary;
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84318 "REP RqVal Req VD"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row Code";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
                field(VarCtl; V)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Rec.Name := 'code';
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row Code";
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84319 "REP RqVal Req ST"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row No";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqVal Log";
        begin
            Log.Add('pM ' + Rec.Name);
            Rec.Modify(true);
            exit(false);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row No" temporary;
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84320 "REP RqVal Req SD"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row No";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqVal Log";
        begin
            Log.Add('pM ' + Rec.Name);
            Rec.Modify(true);
            exit(false);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row No";
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84321 "REP RqVal Req ED"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row No";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnModifyRecord(): Boolean
        var
            Log: Codeunit "REP RqVal Log";
        begin
            Log.Add('pM ' + Rec.Name);
            Log.Fire();
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row No";
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;
}

report 84322 "REP RqVal Req BT"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row Boom";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row Boom" temporary;
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqVal Log";
    begin
        Log.Add('prereport');
    end;
}

report 84323 "REP RqVal Req BD"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row Boom";
        
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row Boom";
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqVal Log";
    begin
        Log.Add('prereport');
    end;
}

report 84324 "REP RqVal Req AT"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP RqVal Row Aft";
        SourceTableTemporary = true;
        layout
        {
            area(Content)
            {
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        trigger OnOpenPage()
        begin
            Rec.Id := 1; Rec.Name := 'one'; Rec.Insert(); Rec.Id := 2; Rec.Name := 'two'; Rec.Insert(); Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Other: Record "REP RqVal Row Aft" temporary;
            Log: Codeunit "REP RqVal Log";
            S: Text;
        begin
            Other.Copy(Rec, true);
            if Other.FindSet() then
                repeat
                    S += Format(Other.Id) + '/' + Other.Name + ' ';
                until Other.Next() = 0;
            Log.Add('qcp rec ' + Format(Rec.Id) + '/' + Rec.Name + ' stored ' + S);
            exit(true);
        end;
    }

    var
        V: Text;

    trigger OnPreReport()
    var
        Log: Codeunit "REP RqVal Log";
    begin
        Log.Add('prereport');
    end;
}

codeunit 84304 "REP RqVal Subs"
{
    var
        Log: Codeunit "REP RqVal Log";

    [EventSubscriber(ObjectType::Table, Database::"REP RqVal Row Aft", 'OnAfterModifyEvent', '', false, false)]
    local procedure AftModify(var Rec: Record "REP RqVal Row Aft"; var xRec: Record "REP RqVal Row Aft"; RunTrigger: Boolean)
    begin
        Log.Add('after ' + Rec.Name);
        Log.Fire();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetGlobalTableTriggerMask', '', false, false)]
    local procedure Mask(TableId: Integer; var TableTriggerMask: Integer)
    begin
        if TableId = Database::"REP RqVal Row Code" then
            TableTriggerMask := 15;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnGlobalModify', '', false, false)]
    local procedure GM(RecRef: RecordRef; xRecRef: RecordRef)
    begin
        if RecRef.Number() = Database::"REP RqVal Row Code" then
            Log.Add('GM ' + Format(RecRef.Field(2).Value()) + ' was ' + Format(xRecRef.Field(2).Value()));
    end;
}

codeunit 84305 "REP RqVal Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REP RqVal Log";

    [Test]
    [HandlerFunctions('HR01')]
    procedure Temp_OnModifyRecord_SetSame_OK()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req MT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'MT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_OnModifyRecord_SetSame_OK');
    end;

    [Test]
    [HandlerFunctions('HR02')]
    procedure Temp_OnModifyRecord_SetSame_Cancel()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req MT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'MT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_OnModifyRecord_SetSame_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR03')]
    procedure Temp_OnModifyRecord_SetBack_OK()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req MT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'MT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; pM one; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_OnModifyRecord_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HR04')]
    procedure Temp_OnModifyRecord_SetBack_Cancel()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req MT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'MT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; pM one; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_OnModifyRecord_SetBack_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR05')]
    procedure Temp_OnModify_SetSame_OK()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req TC");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'TC' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_OnModify_SetSame_OK');
    end;

    [Test]
    [HandlerFunctions('HR06')]
    procedure Temp_OnModify_SetSame_Cancel()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req TC");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'TC' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_OnModify_SetSame_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR07')]
    procedure Temp_OnModify_SetBack_OK()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req TC");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'TC' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM 1 one was one; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_OnModify_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HR08')]
    procedure Temp_OnModify_SetBack_Cancel()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req TC");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'TC' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM 1 one was one; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_OnModify_SetBack_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR09')]
    procedure Db_OnModify_SetSame_OK()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'DC' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Db_OnModify_SetSame_OK');
    end;

    [Test]
    [HandlerFunctions('HR10')]
    procedure Db_OnModify_SetSame_Cancel()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'DC' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Db_OnModify_SetSame_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR11')]
    procedure Db_OnModify_SetBack_OK()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'DC' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM 1 one was one; GM one was one; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Db_OnModify_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HR12')]
    procedure Db_OnModify_SetBack_Cancel()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req DC");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'DC' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM 1 one was one; GM one was one; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Db_OnModify_SetBack_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR13')]
    procedure Db_OnInsertOnly_SetBack_OK()
    var
        R: Record "REP RqVal Row Ins";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req ID");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'ID' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Db_OnInsertOnly_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HR14')]
    procedure Db_OnInsertOnly_SetSame_OK()
    var
        R: Record "REP RqVal Row Ins";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req ID");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'ID' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Db_OnInsertOnly_SetSame_OK');
    end;

    [Test]
    [HandlerFunctions('HR15')]
    procedure Temp_OnInsertOnly_SetBack_OK()
    var
        R: Record "REP RqVal Row Ins";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req IT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'IT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_OnInsertOnly_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HR16')]
    procedure Db_NoCode_SetBack_OK()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req PD");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'PD' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Db_NoCode_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HR17')]
    procedure Db_NoCode_SetOnce_OK()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req PD");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'PD' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/typed stored 1/typed 2/two ; invoked err=; back err= code=; row1 typed modat same false; row2 two; last=no-error', S, 'Db_NoCode_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HR18')]
    procedure Temp_VarEdit_EditOther_OK()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req VT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'VT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM 2 code was two; qcp rec 2/code stored 1/one 2/code ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_VarEdit_EditOther_OK');
    end;

    [Test]
    [HandlerFunctions('HR19')]
    procedure Temp_VarEdit_EditOther_Cancel()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req VT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'VT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM 2 code was two; qcp rec 2/code stored 1/one 2/code ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_VarEdit_EditOther_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR20')]
    procedure Db_VarEdit_EditOther_OK()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req VD");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'VD' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM 2 code was two; GM code was two; qcp rec 2/code stored 1/one 2/code ; invoked err=; back err= code=; row1 one modat same true; row2 code; last=no-error', S, 'Db_VarEdit_EditOther_OK');
    end;

    [Test]
    [HandlerFunctions('HR21')]
    procedure Temp_VarEdit_OnlyCode_OK()
    var
        R: Record "REP RqVal Row Code";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req VT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'VT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM 1 code was one; qcp rec 1/code stored 1/code 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_VarEdit_OnlyCode_OK');
    end;

    [Test]
    [HandlerFunctions('HR22')]
    procedure Temp_ModifyInOnModifyRecord_SetOnce_OK()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req ST");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'ST' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; pM typed; qcp rec 1/typed stored 1/typed 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_ModifyInOnModifyRecord_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HR23')]
    procedure Temp_ModifyInOnModifyRecord_SetOnce_Cancel()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req ST");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'ST' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; pM typed; qcp rec 1/typed stored 1/typed 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Temp_ModifyInOnModifyRecord_SetOnce_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR24')]
    procedure Db_ModifyInOnModifyRecord_SetOnce_OK()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req SD");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'SD' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; pM typed; qcp rec 1/typed stored 1/typed 2/two ; invoked err=; back err= code=; row1 typed modat same false; row2 two; last=no-error', S, 'Db_ModifyInOnModifyRecord_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HR25')]
    procedure Db_ModifyInOnModifyRecord_SetOnce_Cancel()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req SD");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'SD' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; pM typed; qcp rec 1/typed stored 1/typed 2/two ; invoked err=; back err= code=; row1 typed modat same false; row2 two; last=no-error', S, 'Db_ModifyInOnModifyRecord_SetOnce_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR26')]
    procedure Db_ErrorInOnModifyRecord_SetBack_OK()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req ED");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'ED' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; pM one; fire; qcp rec 1/one stored 1/one 2/two ; invoked err=page refuses; back err=page refuses code=Dialog; row1 one modat same true; row2 two; last=no-error', S, 'Db_ErrorInOnModifyRecord_SetBack_OK');
    end;

    [Test]
    [HandlerFunctions('HR27')]
    procedure Db_ErrorInOnModifyRecord_SetBack_Cancel()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req ED");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'ED' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; pM one; fire; qcp rec 1/one stored 1/one 2/two ; invoked err=page refuses; back err=page refuses code=Dialog; row1 one modat same true; row2 two; last=no-error', S, 'Db_ErrorInOnModifyRecord_SetBack_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR28')]
    procedure Db_ErrorInOnModifyRecord_SetOnce_OK()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req ED");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'ED' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; pM typed; fire; qcp rec 1/typed stored 1/one 2/two ; invoked err=page refuses; back err=page refuses code=Dialog; row1 one modat same true; row2 two; last=no-error', S, 'Db_ErrorInOnModifyRecord_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HR29')]
    procedure Db_ErrorInOnModifyRecord_SetSame_OK()
    var
        R: Record "REP RqVal Row No";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req ED");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'ED' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; qcp rec 1/one stored 1/one 2/two ; invoked err=; back err= code=; row1 one modat same true; row2 two; last=no-error', S, 'Db_ErrorInOnModifyRecord_SetSame_OK');
    end;

    [Test]
    [HandlerFunctions('HR30')]
    procedure Temp_ErrorInOnModify_SetOnce_OK()
    var
        R: Record "REP RqVal Row Boom";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req BT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'BT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM typed; fire; qcp rec 1/typed stored 1/one 2/two ; invoked err=page refuses; prereport; back err=page refuses code=Dialog; row1 one modat same true; row2 two; last=no-error', S, 'Temp_ErrorInOnModify_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HR31')]
    procedure Temp_ErrorInOnModify_SetOnce_Cancel()
    var
        R: Record "REP RqVal Row Boom";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req BT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'BT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM typed; fire; qcp rec 1/one stored 1/one 2/two ; invoked err=page refuses; back err=page refuses code=Dialog; row1 one modat same true; row2 two; last=no-error', S, 'Temp_ErrorInOnModify_SetOnce_Cancel');
    end;

    [Test]
    [HandlerFunctions('HR32')]
    procedure Db_ErrorInOnModify_SetOnce_OK()
    var
        R: Record "REP RqVal Row Boom";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req BD");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'BD' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; tM typed; fire; qcp rec 1/typed stored 1/one 2/two ; invoked err=page refuses; prereport; back err=page refuses code=Dialog; other7 false other9 false; row1 one modat same true; row2 two; last=no-error', S, 'Db_ErrorInOnModify_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HR33')]
    procedure Temp_ErrorInOnAfterModify_SetOnce_OK()
    var
        R: Record "REP RqVal Row Aft";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req AT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'AT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; after typed; fire; qcp rec 1/typed stored 1/typed 2/two ; invoked err=page refuses; prereport; back err=page refuses code=Dialog; row1 one modat same true; row2 two; last=no-error', S, 'Temp_ErrorInOnAfterModify_SetOnce_OK');
    end;

    [Test]
    [HandlerFunctions('HR34')]
    procedure Temp_ErrorInOnAfterModify_SetOnce_Cancel()
    var
        R: Record "REP RqVal Row Aft";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req AT");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'AT' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('h; set; after typed; fire; qcp rec 1/typed stored 1/typed 2/two ; invoked err=page refuses; back err=page refuses code=Dialog; row1 one modat same true; row2 two; last=no-error', S, 'Temp_ErrorInOnAfterModify_SetOnce_Cancel');
    end;

    [Test]
    procedure Db_ErrorInOnModify_Uncommitted_OK()
    var
        R: Record "REP RqVal Row Boom";
        Other: Record "REP RqVal Row Oth";
        Stamp: DateTime;
        S: Text;
    begin
        Log.Arm(false);
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        R.Get(1);
        Stamp := R.SystemModifiedAt;
        Sleep(50);
        Other.DeleteAll();
        Commit();
        Other.Id := 7; Other.Name := 'uncommitted'; Other.Insert();
        Log.Take();
        ClearLastError();
        asserterror begin
            Report.Run(Report::"REP RqVal Req BD");
            Log.Add('back err=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
            if 'BD' = 'BD' then
                Log.Add('other7 ' + Format(Other.Get(7), 0, 9) + ' other9 ' + Format(Other.Get(9), 0, 9));
            R.Get(1);
            Log.Add('row1 ' + R.Name + ' modat same ' + Format(R.SystemModifiedAt = Stamp, 0, 9));
            R.Get(2);
            Log.Add('row2 ' + R.Name);
            Error('no-error');
        end;
        Log.Arm(false);
        S := Log.Take();
        S += 'last=' + GetLastErrorText();
        Assert.AreEqual('last=An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.', S, 'Db_ErrorInOnModify_Uncommitted_OK');
    end;

    [RequestPageHandler]
    procedure HR01(var P: TestRequestPage "REP RqVal Req MT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR02(var P: TestRequestPage "REP RqVal Req MT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR03(var P: TestRequestPage "REP RqVal Req MT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR04(var P: TestRequestPage "REP RqVal Req MT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR05(var P: TestRequestPage "REP RqVal Req TC")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR06(var P: TestRequestPage "REP RqVal Req TC")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR07(var P: TestRequestPage "REP RqVal Req TC")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR08(var P: TestRequestPage "REP RqVal Req TC")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR09(var P: TestRequestPage "REP RqVal Req DC")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR10(var P: TestRequestPage "REP RqVal Req DC")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR11(var P: TestRequestPage "REP RqVal Req DC")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR12(var P: TestRequestPage "REP RqVal Req DC")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR13(var P: TestRequestPage "REP RqVal Req ID")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR14(var P: TestRequestPage "REP RqVal Req ID")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR15(var P: TestRequestPage "REP RqVal Req IT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR16(var P: TestRequestPage "REP RqVal Req PD")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR17(var P: TestRequestPage "REP RqVal Req PD")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR18(var P: TestRequestPage "REP RqVal Req VT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.Next();
        P.VarCtl.SetValue('x');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR19(var P: TestRequestPage "REP RqVal Req VT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.Next();
        P.VarCtl.SetValue('x');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR20(var P: TestRequestPage "REP RqVal Req VD")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.Next();
        P.VarCtl.SetValue('x');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR21(var P: TestRequestPage "REP RqVal Req VT")
    begin
        Log.Add('h');
        P.VarCtl.SetValue('x');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR22(var P: TestRequestPage "REP RqVal Req ST")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR23(var P: TestRequestPage "REP RqVal Req ST")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR24(var P: TestRequestPage "REP RqVal Req SD")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR25(var P: TestRequestPage "REP RqVal Req SD")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR26(var P: TestRequestPage "REP RqVal Req ED")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR27(var P: TestRequestPage "REP RqVal Req ED")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR28(var P: TestRequestPage "REP RqVal Req ED")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR29(var P: TestRequestPage "REP RqVal Req ED")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR30(var P: TestRequestPage "REP RqVal Req BT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR31(var P: TestRequestPage "REP RqVal Req BT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR32(var P: TestRequestPage "REP RqVal Req BD")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR33(var P: TestRequestPage "REP RqVal Req AT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.OK().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;

    [RequestPageHandler]
    procedure HR34(var P: TestRequestPage "REP RqVal Req AT")
    begin
        Log.Add('h');
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        Log.Arm(true);
        ClearLastError();
        P.Cancel().Invoke();
        Log.Add('invoked err=' + GetLastErrorText());
    end;
}
