// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables, the pages, the page extension, the subscriber and the log codeunit are the facts the cells flip.
// Probe (al-runner 12785): SetValue on a new record that is then outside the page's view, after RunPageMode = Create. The code that runs at
//   validation comes from a page extension (X), an event subscriber (S) or the page's own trigger (O).
// Cells <source>_<outcome>: Q = quiet, E = raises, W = writes, C = changes a field, M = Message. Wsame = the typed value equals the link's.
// Measured on 28.5: SetValue gives the view error for every quiet source; a raise rolls the row back and shows blank; a changed field stays.
// Not measured: two link fields, temporary table, RunModal; C and W from the own trigger (only Q and M).

table 65326 "PB3 Host"
{
    fields { field(1; "No."; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 65327 "PB3 Doc"
{
    fields
    {
        field(1; "Doc Type"; Option) { OptionMembers = Quote,Order; }
        field(2; "No."; Code[10]) { }
        field(3; "Sell-to No."; Code[10]) { }
        field(4; Name; Text[30]) { }
    }
    keys { key(PK; "Doc Type", "No.") { Clustered = true; } }
}

table 65328 "PB3 Aux"
{
    fields { field(1; "No."; Integer) { AutoIncrement = true; } field(2; Txt; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 65326 "PB3 Log"
{
    SingleInstance = true;

    var
        Entries: TextBuilder;
        Outcome: Text;

    procedure Reset(NewOutcome: Text)
    begin
        Entries.Clear();
        Outcome := NewOutcome;
    end;

    procedure Add(Entry: Text)
    begin
        Entries.Append(Entry);
        Entries.Append(' | ');
    end;

    procedure Get(): Text
    begin
        exit(Entries.ToText());
    end;

    procedure Doc(Step: Text; var Rec: Record "PB3 Doc")
    begin
        Add(StrSubstNo('%1 [%2,%3,%4,%5]', Step, Rec."Doc Type", Rec."No.", Rec."Sell-to No.", Rec.Name));
    end;

    procedure Act(Step: Text; var Rec: Record "PB3 Doc")
    var
        Aux: Record "PB3 Aux";
    begin
        Doc(Step, Rec);
        case Outcome of
            'E':
                Error('PB3 boom');
            'W':
                begin
                    Aux.Txt := 'written';
                    Aux.Insert();
                end;
            'C':
                Rec.Name := 'changed';
            'M':
                Message('PB3 message');
        end;
    end;

    procedure Rows()
    var
        D: Record "PB3 Doc";
        Aux: Record "PB3 Aux";
    begin
        if D.FindSet() then
            repeat
                Doc('docrow', D);
            until D.Next() = 0;
        Add(StrSubstNo('aux=%1', Aux.Count()));
    end;
}

page 65326 "PB3 TExt"
{
    PageType = Card;
    SourceTable = "PB3 Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB3 Log";
}

pageextension 65326 "PB3 TExt Ext" extends "PB3 TExt"
{
    layout
    {
        modify(Sell)
        {
            trigger OnAfterValidate()
            var
                Log: Codeunit "PB3 Log";
            begin
                Log.Act('ext', Rec);
            end;
        }
    }
}

page 65327 "PB3 TSub"
{
    PageType = Card;
    SourceTable = "PB3 Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB3 Log";
}

codeunit 65328 "PB3 Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"PB3 TSub", 'OnAfterValidateEvent', 'Sell', false, false)]
    local procedure After(var Rec: Record "PB3 Doc")
    var
        Log: Codeunit "PB3 Log";
    begin
        Log.Act('sub', Rec);
    end;
}

page 65328 "PB3 TOwn"
{
    PageType = Card;
    SourceTable = "PB3 Doc";
    SourceTableView = where("Doc Type" = filter(Order));

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Sell; Rec."Sell-to No.") { ApplicationArea = All; trigger OnValidate() begin Log.Act('own', Rec); end; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Doc('new', Rec); end;
    trigger OnAfterGetCurrRecord() begin Log.Doc('cur', Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Doc('ins', Rec); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Doc('mod', Rec); exit(true); end;

    var
        Log: Codeunit "PB3 Log";
}

page 65329 "PB3 H"
{
    PageType = Card;
    SourceTable = "PB3 Host";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(X) { ApplicationArea = All; RunObject = page "PB3 TExt"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(S) { ApplicationArea = All; RunObject = page "PB3 TSub"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
            action(O) { ApplicationArea = All; RunObject = page "PB3 TOwn"; RunPageLink = "Sell-to No." = field("No."); RunPageMode = Create; }
        }
    }
}

codeunit 65327 "RPM Create Outside View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PB3 Log";

    local procedure Seed()
    var
        H: Record "PB3 Host";
        D: Record "PB3 Doc";
        Aux: Record "PB3 Aux";
    begin
        H.DeleteAll();
        D.DeleteAll();
        Aux.DeleteAll();
        H."No." := 'H1';
        H.Insert();
    end;

    local procedure Go(Source: Text; Outcome: Text; Value: Text)
    var
        X: TestPage "PB3 TExt";
        S: TestPage "PB3 TSub";
        O: TestPage "PB3 TOwn";
        H: TestPage "PB3 H";
    begin
        Log.Reset(Outcome);
        Seed();
        asserterror begin
            H.OpenEdit();
            case Source of
                'X': begin X.Trap(); H.X.Invoke(); Log.Add('OPENED'); end;
                'S': begin S.Trap(); H.S.Invoke(); Log.Add('OPENED'); end;
                'O': begin O.Trap(); H.O.Invoke(); Log.Add('OPENED'); end;
            end;
            asserterror begin
                case Source of
                    'X': X.Sell.SetValue(Value);
                    'S': S.Sell.SetValue(Value);
                    'O': O.Sell.SetValue(Value);
                end;
                Log.Add('SET-RETURNED');
                Log.Rows();
                Error('PBSET');
            end;
            Log.Add('SET=' + GetLastErrorText());
            case Source of
                'X': begin Log.Add('shown ' + X.Sell.Value + ',' + X.Name.Value); Log.Add('CLOSING'); X.Close(); end;
                'S': begin Log.Add('shown ' + S.Sell.Value + ',' + S.Name.Value); Log.Add('CLOSING'); S.Close(); end;
                'O': begin Log.Add('shown ' + O.Sell.Value + ',' + O.Name.Value); Log.Add('CLOSING'); O.Close(); end;
            end;
            Log.Rows();
            Error('PBSTOP');
        end;
        Log.Add('END=' + GetLastErrorText());
        Assert.AreEqual(Expected(Source, Outcome, Value), Log.Get(), Source + '_' + Outcome + ' ' + Value);
    end;

    var
        Assert: Codeunit Assert;
        OpenL: Label 'new [Order,,,] | cur [Order,,,] | OPENED | ins [Order,,,] | ', Locked = true;
        ViewErrL: Label 'SET=Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'' | ', Locked = true;
        BoomErrL: Label 'SET=Validation error for Field: Sell,  Message = ''PB3 boom (Select Refresh to discard errors)'' | ', Locked = true;
        GoneEndL: Label 'END=Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record. | ', Locked = true;
        MsgL: Label 'MESSAGE PB3 message | ', Locked = true;
        MsgGoneL: Label 'MESSAGE The record that you tried to open is not available. The page will close or show the next record. | ', Locked = true;
        StopL: Label 'aux=0 | END=PBSTOP | ', Locked = true;

    local procedure Expected(Source: Text; Outcome: Text; Value: Text): Text
    var
        Src: Text;
        Shown: Text;
    begin
        case Source of
            'X':
                Src := 'ext [Order,,' + Value + ',] | ';
            'S':
                Src := 'sub [Order,,' + Value + ',] | ';
            'O':
                Src := 'own [Order,,' + Value + ',] | ';
        end;
        Shown := 'shown ' + Value + ', | CLOSING | mod [Order,,' + Value + ',] | ';
        case Outcome of
            'Q', 'W':
                exit(OpenL + Src + ViewErrL + Shown + GoneEndL);
            'E':
                exit(OpenL + Src + BoomErrL + 'shown , | CLOSING | ' + StopL);
            'C':
                exit(OpenL + Src + ViewErrL + 'shown Z9,changed | CLOSING | mod [Order,,Z9,changed] | ' + GoneEndL);
            'M':
                exit(OpenL + Src + MsgL + ViewErrL + Shown + MsgGoneL + StopL);
        end;
        Error('No expected log for %1_%2', Source, Outcome);
    end;

    [MessageHandler]
    procedure Msg(Message: Text[1024])
    begin
        Log.Add('MESSAGE ' + Message);
    end;

    [Test]
    procedure X_Q() begin Go('X', 'Q', 'Z9'); end;
    [Test]
    procedure X_E() begin Go('X', 'E', 'Z9'); end;
    [Test]
    procedure X_W() begin Go('X', 'W', 'Z9'); end;
    [Test]
    procedure X_C() begin Go('X', 'C', 'Z9'); end;
    [Test]
    [HandlerFunctions('Msg')]
    procedure X_M() begin Go('X', 'M', 'Z9'); end;
    [Test]
    procedure X_Wsame() begin Go('X', 'W', 'H1'); end;
    [Test]
    procedure S_Q() begin Go('S', 'Q', 'Z9'); end;
    [Test]
    procedure S_E() begin Go('S', 'E', 'Z9'); end;
    [Test]
    procedure S_W() begin Go('S', 'W', 'Z9'); end;
    [Test]
    procedure S_C() begin Go('S', 'C', 'Z9'); end;
    [Test]
    [HandlerFunctions('Msg')]
    procedure S_M() begin Go('S', 'M', 'Z9'); end;
    [Test]
    procedure S_Wsame() begin Go('S', 'W', 'H1'); end;
    [Test]
    procedure O_Q() begin Go('O', 'Q', 'Z9'); end;
    [Test]
    [HandlerFunctions('Msg')]
    procedure O_M() begin Go('O', 'M', 'Z9'); end;
}
