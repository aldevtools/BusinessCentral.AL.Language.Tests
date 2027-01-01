// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope. Which spelling of an equal key a stored row holds after a database Modify that comes from a page save, from a
//   database variable filled through a temporary record variable, or from a RecordRef.
// Fixtures used: Probe Observer (codeunit 69160); own table 99806, pages 99806 and 99807 and test codeunit 99804 (this file)
// Probe: for al-runner pull request 12606. Every literal asserted below is what BC 28.5 produced; the corpus CI matrix checks it
//   on all versions.
// Pairs, stored/assigned: 1 Straße/Strasse, 2 Strasse/Straße, 3 'AB'/'AB ', 4 'AB '/'AB'.
// Rows are uncommitted unless the case is "committed". Each cell reads the row back by SystemId and shows [key|F] (F = 2 marks
//   the write under test), then the table triggers that ran (M OnModify, R OnRename).
// Not measured: OnAfterValidate of a pageextension or tableextension (the field triggers of the page and table are measured),
//   API pages, subpages, New on a page, and Windows (BC 28.5 on Linux only).
// BC versions: 27, 28, 29
codeunit 99804 "Write Collation Routes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Stored(P: Integer): Text
    begin
        case P of
            1:
                exit('Straße');
            2:
                exit('Strasse');
            3:
                exit('AB');
            4:
                exit('AB ');
        end;
    end;

    local procedure Assigned(P: Integer): Text
    begin
        case P of
            1:
                exit('Strasse');
            2:
                exit('Straße');
            3:
                exit('AB ');
            4:
                exit('AB');
        end;
    end;

    local procedure Seed(var S: Record "FC RouteText"; P: Integer; Mode: Text)
    begin
        S.Reset();
        S.DeleteAll();
        S.Init();
        S.K := 'Zulu';
        S.F := 7;
        S.Insert();
        S.Init();
        S.K := CopyStr(Stored(P), 1, 20);
        S.Other := CopyStr(Assigned(P), 1, 20);
        S.Mode := CopyStr(Mode, 1, 20);
        S.F := 1;
        S.Insert();
    end;

    local procedure RowText(Id: Guid): Text
    var
        R: Record "FC RouteText";
    begin
        if not R.GetBySystemId(Id) then
            exit('[gone]');
        exit('[' + R.K + '|' + Format(R.F) + R.Triggers + ']');
    end;

    local procedure CardCell(P: Integer; Mode: Text): Text
    var
        S: Record "FC RouteText";
        Card: TestPage "FC RouteCard";
    begin
        Seed(S, P, Mode);
        Card.OpenEdit();
        Card.GoToRecord(S);
        case Mode of
            'saverecord':
                Card.SaveIt.Invoke();
            'actionmodify':
                Card.ModifyIt.Invoke();
            else
                Card.G.SetValue(5);
        end;
        Card.Close();
        exit(RowText(S.SystemId));
    end;

    local procedure ListCell(P: Integer; Mode: Text): Text
    var
        S: Record "FC RouteText";
        List: TestPage "FC RouteList";
    begin
        Seed(S, P, Mode);
        List.OpenEdit();
        List.GoToRecord(S);
        case Mode of
            'saverecord':
                List.SaveIt.Invoke();
            'actionmodify':
                List.ModifyIt.Invoke();
            else
                List.G.SetValue(5);
        end;
        List.Close();
        exit(RowText(S.SystemId));
    end;

    local procedure PageCells(OnList: Boolean; Mode: Text) Result: Text
    var
        P: Integer;
        Row: Text;
    begin
        Result := Mode;
        for P := 1 to 4 do begin
            ClearLastError();
            Row := '';
            // the error at the end takes the rows of the cell away again
            asserterror begin
                if OnList then
                    Row := ListCell(P, Mode)
                else
                    Row := CardCell(P, Mode);
                Error('done');
            end;
            if GetLastErrorText() <> 'done' then
                Row := '{' + GetLastErrorText() + '}';
            Result += Row;
        end;
        Result += ' ';
    end;

    local procedure PageAll(OnList: Boolean) Result: Text
    var
        Mode: Text;
    begin
        foreach Mode in 'onmodify-false,onmodify-true,onmodify-assign,validate,validate-assign,saverecord,actionmodify'.Split(',') do
            Result += PageCells(OnList, Mode);
    end;

    // shows the row right after the field edit, with the page still open, and again after the page is closed
    local procedure CardEdit(P: Integer; Mode: Text) Row: Text
    var
        S: Record "FC RouteText";
        Card: TestPage "FC RouteCard";
    begin
        Seed(S, P, Mode);
        if Mode = 'committed' then begin
            S.Mode := 'validate';
            S.Modify();
            Commit();
        end;
        Card.OpenEdit();
        Card.GoToRecord(S);
        if Mode = 'prepare-edit' then
            Card.PrepareIt.Invoke();
        Card.G.SetValue(5);
        Row := RowText(S.SystemId);
        Card.Close();
        Row += RowText(S.SystemId);
    end;

    local procedure ListEdit(P: Integer; Mode: Text) Row: Text
    var
        S: Record "FC RouteText";
        List: TestPage "FC RouteList";
    begin
        Seed(S, P, Mode);
        if Mode = 'committed' then begin
            S.Mode := 'validate';
            S.Modify();
            Commit();
        end;
        List.OpenEdit();
        List.GoToRecord(S);
        if Mode = 'prepare-edit' then
            List.PrepareIt.Invoke();
        List.G.SetValue(5);
        Row := RowText(S.SystemId);
        List.Close();
        Row += RowText(S.SystemId);
    end;

    local procedure EditAll(OnList: Boolean) Result: Text
    var
        Mode: Text;
        Row: Text;
        P: Integer;
    begin
        foreach Mode in 'validate,validate-get,validate-modify1st,validate-saverec,table-validate,table-assign,prepare-edit,committed'.Split(',') do begin
            Result += Mode;
            for P := 1 to 4 do begin
                Row := '';
                ClearLastError();
                asserterror begin
                    if OnList then
                        Row := ListEdit(P, Mode)
                    else
                        Row := CardEdit(P, Mode);
                    Error('done');
                end;
                if GetLastErrorText() <> 'done' then
                    Row := '{' + GetLastErrorText() + '}';
                Result += Row;
            end;
            Result += ' ';
        end;
    end;

    local procedure Write(var V: Record "FC RouteText"; P: Integer; Id: Guid): Text
    begin
        V.K := CopyStr(Assigned(P), 1, 20);
        V.F := 2;
        if not V.Modify() then
            exit('[false]');
        exit(RowText(Id));
    end;

    local procedure ByValueTemp(T: Record "FC RouteText" temporary; var V: Record "FC RouteText")
    begin
        V := T;
    end;

    local procedure ByVarTemp(var T: Record "FC RouteText" temporary; var V: Record "FC RouteText")
    begin
        V := T;
    end;

    local procedure TempCell(P: Integer; Route: Text): Text
    var
        W: Record "FC RouteText";
        V: Record "FC RouteText";
        T: Record "FC RouteText" temporary;
    begin
        Seed(W, P, '');
        W.Get(Stored(P));
        case Route of
            'direct':
                V := W;
            'assign':
                begin
                    T := W;
                    V := T;
                end;
            'byvalue':
                begin
                    T := W;
                    ByValueTemp(T, V);
                end;
            'byvar':
                begin
                    T := W;
                    ByVarTemp(T, V);
                end;
            'copy':
                begin
                    T.Copy(W);
                    V := T;
                end;
            'copy-copy':
                begin
                    T.Copy(W);
                    V.Copy(T);
                end;
            'transferfields-in':
                begin
                    T.TransferFields(W);
                    V := T;
                end;
            'transferfields-out':
                begin
                    T := W;
                    V.TransferFields(T);
                end;
            'transferfields-both':
                begin
                    T.TransferFields(W);
                    V.TransferFields(T);
                end;
            'tempinsert':
                begin
                    T := W;
                    T.Insert();
                    V := T;
                end;
            'tempget':
                begin
                    T := W;
                    T.Insert();
                    T.Get(Stored(P));
                    V := T;
                end;
        end;
        exit(Write(V, P, W.SystemId));
    end;

    local procedure RefRead(var Ref: RecordRef; W: Record "FC RouteText"; Read: Text)
    var
        KeyRef: FieldRef;
    begin
        Ref.Open(Database::"FC RouteText");
        case Read of
            'get':
                Ref.Get(W.RecordId());
            'findfirst':
                begin
                    KeyRef := Ref.Field(W.FieldNo(F));
                    KeyRef.SetRange(1);
                    Ref.FindFirst();
                end;
            'findset':
                begin
                    KeyRef := Ref.Field(W.FieldNo(F));
                    KeyRef.SetRange(1);
                    Ref.FindSet();
                end;
            'systemid':
                Ref.GetBySystemId(W.SystemId);
            'gettable':
                begin
                    W.Get(W.K);
                    Ref.GetTable(W);
                end;
            'none':
                begin
                    Ref.Field(W.FieldNo(K)).Value := W.K;
                end;
        end;
    end;

    local procedure RefCell(P: Integer; Read: Text; Route: Text): Text
    var
        W: Record "FC RouteText";
        V: Record "FC RouteText";
        Ref: RecordRef;
    begin
        Seed(W, P, '');
        RefRead(Ref, W, Read);
        case Route of
            'refmodify':
                begin
                    Ref.Field(W.FieldNo(K)).Value := Assigned(P);
                    Ref.Field(W.FieldNo(F)).Value := 2;
                    if not Ref.Modify() then
                        exit('[false]');
                    exit(RowText(W.SystemId));
                end;
            'settable':
                begin
                    Ref.SetTable(V);
                    exit(Write(V, P, W.SystemId));
                end;
            'assign-settable':
                begin
                    Ref.Field(W.FieldNo(K)).Value := Assigned(P);
                    Ref.SetTable(V);
                    exit(Write(V, P, W.SystemId));
                end;
        end;
    end;

    local procedure Check(Observed: Text; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', Observed);
        Observer.Expect('result', Expected);
        Observer.Verify();
    end;

    // the four pairs of one case: the key is the assigned spelling when Respelled, else the stored one
    local procedure Row(P: Integer; Respelled: Boolean; Tail: Text): Text
    begin
        if Respelled then
            exit('[' + Assigned(P) + '|' + Tail + ']');
        exit('[' + Stored(P) + '|' + Tail + ']');
    end;

    local procedure Same(Name: Text; Respelled: Boolean; Tail: Text) Result: Text
    var
        P: Integer;
    begin
        Result := Name;
        for P := 1 to 4 do
            Result += Row(P, Respelled, Tail);
        Result += ' ';
    end;

    // per pair the row with the page still open, then the row after the page is closed
    local procedure OpenThenClosed(Name: Text; OpenRespelled: Boolean; OpenTail: Text; ClosedRespelled: Boolean; ClosedTail: Text) Result: Text
    var
        P: Integer;
    begin
        Result := Name;
        for P := 1 to 4 do
            Result += Row(P, OpenRespelled, OpenTail) + Row(P, ClosedRespelled, ClosedTail);
        Result += ' ';
    end;

    // the tail is F and then the table triggers that ran: M OnModify, R OnRename
    local procedure PageExpected(): Text
    begin
        exit(
            Same('onmodify-false', false, '2') + Same('onmodify-true', false, '2M') + Same('onmodify-assign', false, '2M') +
            Same('validate', true, '2R') + Same('validate-assign', true, '2R') + Same('saverecord', false, '2M') +
            Same('actionmodify', false, '2'));
    end;

    local procedure EditExpected(): Text
    begin
        exit(
            OpenThenClosed('validate', false, '2', true, '2R') + OpenThenClosed('validate-get', false, '2', true, '2R') +
            OpenThenClosed('validate-modify1st', false, '2', true, '2R') +
            OpenThenClosed('validate-saverec', false, '2M', false, '2M') +
            OpenThenClosed('table-validate', false, '2', true, '2R') + OpenThenClosed('table-assign', false, '1', true, '2R') +
            OpenThenClosed('prepare-edit', true, '2R', true, '2RM') + OpenThenClosed('committed', false, '2', true, '2R'));
    end;

    [Test]
    procedure CardSavesKeyOfOtherSpelling()
    begin
        Check(PageAll(false), PageExpected());
    end;

    [Test]
    procedure ListSavesKeyOfOtherSpelling()
    begin
        Check(PageAll(true), PageExpected());
    end;

    [Test]
    procedure CardFieldEditKeyOfOtherSpelling()
    begin
        Check(EditAll(false), EditExpected());
    end;

    [Test]
    procedure ListFieldEditKeyOfOtherSpelling()
    begin
        Check(EditAll(true), EditExpected());
    end;

    [Test]
    procedure ModifyAfterATemporaryVariable()
    var
        Observed: Text;
        Route: Text;
        P: Integer;
    begin
        foreach Route in 'direct,assign,byvalue,byvar,copy,copy-copy,transferfields-in,transferfields-out,transferfields-both,tempinsert,tempget'.Split(',') do begin
            Observed += Route;
            for P := 1 to 4 do
                Observed += TempCell(P, Route);
            Observed += ' ';
        end;
        Check(Observed,
            Same('direct', false, '2') + Same('assign', false, '2') + Same('byvalue', false, '2') + Same('byvar', false, '2') +
            Same('copy', false, '2') + Same('copy-copy', false, '2') + Same('transferfields-in', true, '2') +
            Same('transferfields-out', true, '2') + Same('transferfields-both', true, '2') + Same('tempinsert', false, '2') +
            Same('tempget', false, '2'));
    end;

    [Test]
    procedure ModifyAfterARecordRefRead()
    var
        Observed: Text;
        Read: Text;
        Route: Text;
        P: Integer;
    begin
        foreach Read in 'get,findfirst,findset,systemid,gettable,none'.Split(',') do
            foreach Route in 'refmodify,settable,assign-settable'.Split(',') do begin
                Observed += Read + '.' + Route;
                for P := 1 to 4 do
                    Observed += RefCell(P, Read, Route);
                Observed += ' ';
            end;
        Check(Observed, RefExpected());
    end;

    local procedure RefExpected() Result: Text
    var
        Read: Text;
    begin
        foreach Read in 'get,findfirst,findset,systemid,gettable'.Split(',') do
            Result += Same(Read + '.refmodify', false, '2') + Same(Read + '.settable', false, '2') +
                Same(Read + '.assign-settable', false, '2');
        Result += Same('none.refmodify', true, '2') + Same('none.settable', true, '2') + Same('none.assign-settable', true, '2');
    end;
}

// local object: its own pages and fields are what the test measures
table 99806 "FC RouteText"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
        field(3; G; Integer)
        {
            trigger OnValidate()
            begin
                if Mode = 'table-validate' then begin
                    Respell();
                    Modify();
                end;
                if Mode = 'table-assign' then
                    Respell();
            end;
        }
        field(4; Other; Text[20]) { }
        field(5; Mode; Text[20]) { }
        // which table triggers ran for the writes of the row
        field(6; Triggers; Text[50]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }

    trigger OnModify()
    begin
        Triggers := CopyStr(Triggers + 'M', 1, 50);
    end;

    trigger OnRename()
    begin
        Triggers := CopyStr(Triggers + 'R', 1, 50);
    end;

    procedure Respell()
    begin
        K := Other;
        F := 2;
    end;
}

page 99806 "FC RouteCard"
{
    PageType = Card;
    SourceTable = "FC RouteText";

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(F; Rec.F) { ApplicationArea = All; }
            field(G; Rec.G)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    case Rec.Mode of
                        'validate':
                            begin
                                Rec.Respell();
                                Rec.Modify();
                            end;
                        'validate-assign':
                            Rec.Respell();
                        'validate-get':
                            begin
                                Rec.Get(Rec.K);
                                Rec.Respell();
                                Rec.Modify();
                            end;
                        'validate-modify1st':
                            begin
                                Rec.Modify();
                                Rec.Respell();
                                Rec.Modify();
                            end;
                        'validate-saverec':
                            begin
                                Rec.Respell();
                                CurrPage.SaveRecord();
                            end;
                    end;
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SaveIt)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Respell();
                    CurrPage.SaveRecord();
                end;
            }
            action(ModifyIt)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Respell();
                    Rec.Modify();
                end;
            }
            action(PrepareIt)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Respell();
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        case Rec.Mode of
            'onmodify-false', 'onmodify-true':
                begin
                    Rec.Respell();
                    Rec.Modify();
                    exit(Rec.Mode = 'onmodify-true');
                end;
            'onmodify-assign':
                Rec.Respell();
        end;
        exit(true);
    end;
}

page 99807 "FC RouteList"
{
    PageType = List;
    SourceTable = "FC RouteText";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(K; Rec.K) { ApplicationArea = All; }
                field(F; Rec.F) { ApplicationArea = All; }
                field(G; Rec.G)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        case Rec.Mode of
                            'validate':
                                begin
                                    Rec.Respell();
                                    Rec.Modify();
                                end;
                            'validate-assign':
                                Rec.Respell();
                            'validate-get':
                                begin
                                    Rec.Get(Rec.K);
                                    Rec.Respell();
                                    Rec.Modify();
                                end;
                            'validate-modify1st':
                                begin
                                    Rec.Modify();
                                    Rec.Respell();
                                    Rec.Modify();
                                end;
                            'validate-saverec':
                                begin
                                    Rec.Respell();
                                    CurrPage.SaveRecord();
                                end;
                        end;
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SaveIt)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Respell();
                    CurrPage.SaveRecord();
                end;
            }
            action(ModifyIt)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Respell();
                    Rec.Modify();
                end;
            }
            action(PrepareIt)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Respell();
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    begin
        case Rec.Mode of
            'onmodify-false', 'onmodify-true':
                begin
                    Rec.Respell();
                    Rec.Modify();
                    exit(Rec.Mode = 'onmodify-true');
                end;
            'onmodify-assign':
                Rec.Respell();
        end;
        exit(true);
    end;
}
