// Fixtures for R12473ErrTests.al: a save that raises before an action.
// Site: T = table OnModify, P = page OnModifyRecord, S = OnAfterModifyEvent subscriber, E = page extension OnModifyRecord.
codeunit 87940 "QK Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        SiteName: Text;
        KindNo: Integer;
        Armed: Boolean;

    procedure Add(Line: Text)
    begin
        if Entries <> '' then
            Entries += ' ';
        Entries += Line;
    end;

    procedure Take(): Text
    var
        R: Text;
    begin
        R := '[' + Entries + ']';
        Entries := '';
        exit(R);
    end;

    procedure Arm(Site: Text; Kind: Integer)
    begin
        SiteName := Site;
        KindNo := Kind;
        Armed := true;
        Entries := '';
    end;

    // The armed site raises its error, once. 'after' shows that the code after the raising statement ran.
    procedure Fire(Site: Text; var Row: Record "QK Row")
    begin
        if not (Armed and (Site = SiteName)) then
            exit;
        Armed := false;
        Add('F');
        Raise(Row);
        Add('after');
    end;

    local procedure Raise(var Row: Record "QK Row")
    var
        Other: Record "QK Row";
        Info: ErrorInfo;
        Short: Text[10];
        LongText: Text;
        Zero: Integer;
        Number: Integer;
    begin
        case KindNo of
            1:
                Error('plain');
            10:
                begin
                    Other."Line No." := 10000;
                    Other.Insert();
                end;
            11:
                Other.Get(999);
            12:
                begin
                    Other."Line No." := 999;
                    Other.Modify();
                end;
            13:
                begin
                    Other."Line No." := 999;
                    Other.Delete();
                end;
            14:
                Row.FieldError(Description, 'is wrong');
            15:
                Number := 1 div Zero;
            16:
                Evaluate(Number, 'abc');
            17:
                begin
                    LongText := '012345678901234';
                    Short := LongText;
                end;
            18:
                Error('');
            19:
                begin
                    Info := ErrorInfo.Create('info raised');
                    Error(Info);
                end;
            20:
                Collected();
            21:
                Row.TestField(Description, 'zz');
            22:
                Message('hello');
            23:
                if Confirm('sure?') then
                    Add('yes')
                else
                    Add('no');
        end;
    end;

    [ErrorBehavior(ErrorBehavior::Collect)]
    local procedure Collected()
    var
        Info: ErrorInfo;
    begin
        Info := ErrorInfo.Create('collected raised');
        Info.Collectible := true;
        Error(Info);
    end;

    procedure Stored(): Text
    var
        Row: Record "QK Row";
        N: Integer;
    begin
        N := Row.Count();
        if not Row.Get(10000) then
            exit('<none>');
        if N = 1 then
            exit(Row.Description);
        exit(Row.Description + '/' + Format(N));
    end;
}
table 87940 "QK Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; Description; Text[30]) { }
    }
    keys { key(PK; "Line No.") { Clustered = true; } }

    trigger OnModify()
    var
        Log: Codeunit "QK Log";
    begin
        Log.Add('OM(' + Log.Stored() + ')');
        Log.Fire('T', Rec);
    end;
}
codeunit 87941 "QK Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"QK Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure After(var Rec: Record "QK Row")
    var
        Log: Codeunit "QK Log";
    begin
        if Rec.IsTemporary() then
            exit;
        Log.Add('SA(' + Log.Stored() + ')');
        Log.Fire('S', Rec);
    end;
}
page 87940 "QK Card"
{
    PageType = Card;
    SourceTable = "QK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { }
            field(Description; Rec.Description) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "QK Log";
                begin
                    Log.Add('A(' + Log.Stored() + ')');
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "QK Log";
    begin
        Log.Add('R');
        Log.Fire('P', Rec);
        exit(true);
    end;
}
page 87941 "QK List"
{
    PageType = List;
    SourceTable = "QK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { }
                field(Description; Rec.Description) { }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "QK Log";
                begin
                    Log.Add('A(' + Log.Stored() + ')');
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "QK Log";
    begin
        Log.Add('R');
        Log.Fire('P', Rec);
        exit(true);
    end;
}
page 87943 "QK Doc"
{
    PageType = Document;
    SourceTable = "QK Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { }
            field(Description; Rec.Description) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "QK Log";
                begin
                    Log.Add('A(' + Log.Stored() + ')');
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "QK Log";
    begin
        Log.Add('R');
        Log.Fire('P', Rec);
        exit(true);
    end;
}
pageextension 87940 "QK Card Ext" extends "QK Card"
{
    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "QK Log";
    begin
        Log.Fire('E', Rec);
        exit(true);
    end;
}
pageextension 87941 "QK List Ext" extends "QK List"
{
    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "QK Log";
    begin
        Log.Fire('E', Rec);
        exit(true);
    end;
}
table 87941 "QK W Row"
{
    DataClassification = SystemMetadata;

    fields { field(1; "Line No."; Integer) { } }
    keys { key(PK; "Line No.") { Clustered = true; } }
}
page 87942 "QK W"
{
    PageType = Card;
    SourceTable = "QK W Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout { area(Content) { field("Line No."; Rec."Line No.") { } } }
    actions
    {
        area(Processing)
        {
            action(Ping)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Log: Codeunit "QK Log";
                begin
                    Log.Add('A');
                end;
            }
        }
    }
}
codeunit 87942 "QK Driver"
{
    procedure Init()
    var
        Row: Record "QK Row";
        WRow: Record "QK W Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Line No." := 10000;
        Row.Description := 'a';
        Row.Insert();
        WRow.DeleteAll();
        WRow."Line No." := 1;
        WRow.Insert();
        Commit();
        ClearLastError();
    end;

    local procedure Err(): Text
    begin
        if GetLastErrorText() = 'X' then
            exit('ok');
        exit('!' + CopyStr(GetLastErrorText(), 1, 45) + '{' + GetLastErrorCode() + '}');
    end;

    procedure Card(Same: Boolean; Site: Text; Kind: Integer): Text
    var
        Log: Codeunit "QK Log";
        P: TestPage "QK Card";
        W: TestPage "QK W";
        R: Text;
    begin
        Init();
        if not Same then
            W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        Log.Arm(Site, Kind);
        asserterror
        begin
            if Same then
                P.Ping.Invoke()
            else
                W.Ping.Invoke();
            Error('X');
        end;
        R := '1' + Err() + Log.Take() + Log.Stored();
        asserterror
        begin
            Log.Add(P.Description.Value + ' n=' + Format(P.ValidationErrorCount()));
            if P.ValidationErrorCount() > 0 then
                Log.Add('v=' + CopyStr(P.GetValidationError(1), 1, 35));
            Error('X');
        end;
        R += '|p' + Err() + Log.Take();
        asserterror
        begin
            if Same then
                P.Ping.Invoke()
            else
                W.Ping.Invoke();
            Error('X');
        end;
        R += '|2' + Err() + Log.Take() + Log.Stored();
        asserterror
        begin
            P.Close();
            Error('X');
        end;
        R += '|3' + Err() + Log.Take() + Log.Stored();
        exit(R);
    end;

    procedure List(Same: Boolean; Site: Text; Kind: Integer): Text
    var
        Log: Codeunit "QK Log";
        P: TestPage "QK List";
        W: TestPage "QK W";
        R: Text;
    begin
        Init();
        if not Same then
            W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        Log.Arm(Site, Kind);
        asserterror
        begin
            if Same then
                P.Ping.Invoke()
            else
                W.Ping.Invoke();
            Error('X');
        end;
        R := '1' + Err() + Log.Take() + Log.Stored();
        asserterror
        begin
            Log.Add(P.Description.Value + ' n=' + Format(P.ValidationErrorCount()));
            if P.ValidationErrorCount() > 0 then
                Log.Add('v=' + CopyStr(P.GetValidationError(1), 1, 35));
            Error('X');
        end;
        R += '|p' + Err() + Log.Take();
        asserterror
        begin
            if Same then
                P.Ping.Invoke()
            else
                W.Ping.Invoke();
            Error('X');
        end;
        R += '|2' + Err() + Log.Take() + Log.Stored();
        asserterror
        begin
            P.Close();
            Error('X');
        end;
        R += '|3' + Err() + Log.Take() + Log.Stored();
        exit(R);
    end;

    procedure Doc(Same: Boolean; Site: Text; Kind: Integer): Text
    var
        Log: Codeunit "QK Log";
        P: TestPage "QK Doc";
        W: TestPage "QK W";
        R: Text;
    begin
        Init();
        if not Same then
            W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        Log.Arm(Site, Kind);
        asserterror
        begin
            if Same then
                P.Ping.Invoke()
            else
                W.Ping.Invoke();
            Error('X');
        end;
        R := '1' + Err() + Log.Take() + Log.Stored();
        asserterror
        begin
            Log.Add(P.Description.Value + ' n=' + Format(P.ValidationErrorCount()));
            if P.ValidationErrorCount() > 0 then
                Log.Add('v=' + CopyStr(P.GetValidationError(1), 1, 35));
            Error('X');
        end;
        R += '|p' + Err() + Log.Take();
        asserterror
        begin
            if Same then
                P.Ping.Invoke()
            else
                W.Ping.Invoke();
            Error('X');
        end;
        R += '|2' + Err() + Log.Take() + Log.Stored();
        asserterror
        begin
            P.Close();
            Error('X');
        end;
        R += '|3' + Err() + Log.Take() + Log.Stored();
        exit(R);
    end;

    // The save raises and the caller does not look at it: returns after the validation error count was checked.
    procedure Green(Same: Boolean; Kind: Integer): Integer
    var
        Log: Codeunit "QK Log";
        P: TestPage "QK Card";
        W: TestPage "QK W";
    begin
        Init();
        if not Same then
            W.OpenEdit();
        P.OpenEdit();
        P.GoToKey(10000);
        P.Description.SetValue('typed');
        Log.Arm('T', Kind);
        if Same then
            P.Ping.Invoke()
        else
            W.Ping.Invoke();
        exit(P.ValidationErrorCount());
    end;
}
