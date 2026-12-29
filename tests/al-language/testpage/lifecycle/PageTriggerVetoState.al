// What a test page does after a page trigger answered No to a write, and after an earlier call on the page raised
// (al-runner pull request 12377).
//   H1: a page call raises first (a field's OnValidate, a page action, or both), then the write that the trigger vetoes.
//   H2: the insert is vetoed because the test typed a key that is stored already; then more writes on the same row.
//   H3: the modify of row 1 is vetoed, then the test moves away and back.
//   H4: the modify of row 2 is vetoed, then one other page call.
// A cell id is <H>.<page>.<form>.<variant>. Page: C = card, L = list, S and P = list part (P is the host card with the
// part); U = trigger with an unnamed return value, N = named return value, X = the trigger is in a page extension only;
// 0 and 1 = DelayedInsert off and on. Form of the answer: Y = the trigger lets the write pass; E = exit(false) in a
// named trigger; N = the named value set to false; V = set to false by a var parameter; X = the extension's trigger does
// exit(false).
// A cell's result is one text: each call that raised or returned false, what the page showed, {the triggers that ran},
// the rows left as Id Name (+Other), and whether the page is still open. Trigger names: I OnInsertRecord, M
// OnModifyRecord, XI and XM the same in the extension, Ti and Tm the table's OnInsert and OnModify, A the page action,
// HA the host's action, Cl OnClosePage. Errors: the codes of Tag in "PTA V4 State".
// Measured with a standalone app on a local BC 28.5 before these files were written.
// Fixtures used: Assert (60021), and the objects in PageTriggerVeto*.al.
table 81900 "PTA V4 Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Other; Text[30])
        {
            trigger OnValidate()
            begin
                if Other = 'bad' then
                    Error('boom');
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInsert() begin S.Log('Ti'); end;
    trigger OnModify() begin S.Log('Tm'); end;

    var
        S: Codeunit "PTA V4 State";
}

table 81901 "PTA V4 Head"
{
    fields { field(1; Id; Integer) { } field(2; Txt; Text[30]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 81900 "PTA V4 State"
{
    SingleInstance = true;

    var
        T: Text;
        O: Text;
        Ans: Text;
        Trig: Text;
        Veto: Text;
        Ops: Text;
        Catch: Text;

    procedure Init(NewTrig: Text; NewAns: Text; NewVeto: Text)
    begin
        Trig := NewTrig;
        Ans := NewAns;
        Veto := NewVeto;
        T := '';
        O := '';
        Ops := '';
        Catch := '';
    end;

    // The calls a page handler makes, and the ones among them it wraps in asserterror.
    procedure Handler(NewOps: Text; NewCatch: Text)
    begin
        Ops := NewOps;
        Catch := NewCatch;
    end;

    procedure HandlerOps(): List of [Text]
    begin
        exit(Ops.Split(' '));
    end;

    procedure Caught(Op: Text): Boolean
    begin
        exit((Op <> '') and Catch.Contains(Op));
    end;

    procedure Log(What: Text)
    begin
        T += What + ' ';
    end;

    procedure Out(What: Text)
    begin
        O += What + ' ';
    end;

    procedure Err(Op: Text)
    begin
        Out(Op + '!' + Tag(GetLastErrorCode() + ':' + GetLastErrorText()));
        ClearLastError();
    end;

    procedure Trace(): Text
    begin
        exit(T.TrimEnd());
    end;

    procedure Outs(): Text
    begin
        exit(O);
    end;

    procedure PageAns(Which: Text; Id: Integer): Integer
    begin
        if (Which <> Trig) or not Veto.Contains(Format(Id)) then
            exit(0);
        case Ans of
            'E':
                exit(1);
            'N':
                exit(2);
            'V':
                exit(3);
        end;
        exit(0);
    end;

    procedure ExtNo(Which: Text; Id: Integer): Boolean
    begin
        exit((Which = Trig) and Veto.Contains(Format(Id)) and (Ans = 'X'));
    end;

    procedure SetNo(var Ok: Boolean)
    begin
        Ok := false;
    end;

    procedure Tag(E: Text): Text
    var
        KeyTaken: Text;
    begin
        while E.Contains('  ') do
            E := E.Replace('  ', ' ');
        E := E.Replace('PTA V4 Row', 'T').Replace('\', ' ');
        KeyTaken := 'The record in table T already exists. Identification fields and values: Id=''2''';
        if E.StartsWith('TestValidation:Validation error for Field: , Message = ''The view is filtered, and the entry is outside the filter.') then
            exit('E1');
        if E.StartsWith('MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available.') then
            exit('E2');
        if E.StartsWith('TestPageNotOpened:The TestPage is not open.') then
            exit('E9');
        if E = 'TestValidation:Validation error for Field: Other, Message = ''boom''' then
            exit('Eb');
        if E = 'TestValidation:Validation error for Field: Other, Message = ''boom (Select Refresh to discard errors)''' then
            exit('Ed');
        if E = 'AssertError:An error was expected inside an ASSERTERROR statement.' then
            exit('Ea');
        if E = 'TestWrapped:Dialog:act' then
            exit('Ex');
        if E = 'TestValidation:Validation error for Field: , Message = ''' + KeyTaken + '''' then
            exit('Ee');
        if E = 'TestValidation:Validation error for Field: Other, Message = ''This field cannot be validated since the key fields are not valid.''' then
            exit('Ek');
        if E = 'TestWrapped:' + KeyTaken then
            exit('Ew');
        if E.StartsWith('TestCodeUnit:The RunModal procedure could not close the page ') and E.EndsWith(' as it has already been closed.') then
            exit('Er');
        if E = 'TestWrapped:The T does not exist. Identification fields and values: Id=''1''' then
            exit('En');
        exit('[' + E + ']');
    end;
}

codeunit 81902 "PTA V4 Run"
{
    var
        S: Codeunit "PTA V4 State";
        Assert: Codeunit Assert;
        Prefix: Text;

    procedure Start(NewPrefix: Text)
    begin
        Prefix := NewPrefix;
    end;

    // Runs each cell of the space separated list Prefix.<cell> and compares its result.
    procedure Check(Cells: Text; Expected: Text)
    var
        Suffix: Text;
        Id: Text;
    begin
        foreach Suffix in Cells.Split(' ') do begin
            Id := Prefix + '.' + Suffix;
            Assert.AreEqual(Expected, RunCell(Id), Id);
        end;
    end;

    local procedure RunCell(Id: Text): Text
    var
        P: List of [Text];
    begin
        P := Id.Split('.');
        case P.Get(1) of
            'H1':
                exit(EarlierRaise(P));
            'H2':
                exit(KeyTaken(P));
            'H3':
                exit(MoveBack(P));
            'H4':
                exit(Cell(P.Get(2), P.Get(3), 'M', '2', 'oe G2 n ' + P.Get(4) + ' v C', '', ''));
        end;
    end;

    // H1.page.form.mode.raise.call. Mode: I = the vetoed write is the insert of a new row 1, M = the modify of row 1.
    // Raise: - none, V a field's OnValidate under asserterror, E an action under asserterror, B both, VA and EA the same
    // after the vetoed write, W the OnValidate error caught by Codeunit.Run. Call: C Close, X Next, A an action.
    local procedure EarlierRaise(P: List of [Text]): Text
    var
        Ops: Text;
        Pre: Text;
        Post: Text;
    begin
        case P.Get(5) of
            'V':
                Pre := 'V';
            'E':
                Pre := 'E';
            'B':
                Pre := 'V E';
            'W':
                Pre := 'W';
            'VA':
                Post := 'V';
            'EA':
                Post := 'E';
        end;
        if P.Get(4) = 'I' then
            Ops := 'on k1 '
        else
            Ops := 'oe ';
        Ops += Pre + ' n ' + Post + ' ' + P.Get(6) + ' v C';
        exit(Cell(P.Get(2), P.Get(3), P.Get(4), '1', Ops, '', ''));
    end;

    // H2.page.form.route.variant. Route: ON OpenNew, EN OpenEdit and New, MD RunModal, PR Page.Run (MD and PR run the
    // calls in the handler). Variant: p plain, n = asserterror round the Name write, s = round Name and Other.
    local procedure KeyTaken(P: List of [Text]): Text
    var
        Ops: Text;
        Catch: Text;
        InHandler: Text;
    begin
        case P.Get(4) of
            'ON':
                Ops := 'on k2 v n v S v C';
            'EN':
                Ops := 'oe w k2 v n v S v C';
            'MD':
                begin
                    Ops := 'md';
                    InHandler := 'w k2 v n v S v C';
                end;
            'PR':
                begin
                    Ops := 'pr';
                    InHandler := 'w k2 v n v S v C';
                end;
        end;
        case P.Get(5) of
            'n':
                Catch := 'n';
            's':
                Catch := 'n S';
        end;
        exit(Cell(P.Get(2), P.Get(3), 'I', '2', Ops, InHandler, Catch));
    end;

    // H3.page.form.sequence. X Next, P Previous, F First, L Last, G GoToKey, m another write, T1 and T2 the test writes
    // row 1 or 2 itself, v reads the page.
    local procedure MoveBack(P: List of [Text]): Text
    var
        Ops: Text;
        Veto: Text;
    begin
        Veto := '1';
        case P.Get(4) of
            '1':
                Ops := 'X v P v';
            '2':
                Ops := 'X v X v P v P v';
            '3':
                Ops := 'X v F v';
            '4':
                Ops := 'L v F v';
            '5':
                Ops := 'L v P v P v';
            '6':
                Ops := 'G2 v G1 v';
            '7':
                Ops := 'X v m v P v X v';
            '8':
                begin
                    Ops := 'X v m v P v X v';
                    Veto := '12';
                end;
            '9':
                Ops := 'X v T1 P v';
            '10':
                Ops := 'X v T2 P v X v';
            '11':
                Ops := 'G3 v G1 v';
            '12':
                Ops := 'F v X v P v';
            '13':
                Ops := 'X v X v X v P v P v P v';
            '14':
                Ops := 'X v P v X v P v';
        end;
        exit(Cell(P.Get(2), P.Get(3), 'M', Veto, 'oe n ' + Ops + ' C', '', ''));
    end;

    local procedure ResetData(Modifying: Boolean)
    var
        Row: Record "PTA V4 Row";
        Head: Record "PTA V4 Head";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do
            if (I > 1) or Modifying then begin
                Row.Init();
                Row.Id := I;
                Row.Name := 'a';
                Row.Insert();
            end;
        Head.DeleteAll();
        Head.Init();
        Head.Id := 1;
        Head.Insert();
    end;

    local procedure Dump() Result: Text
    var
        Row: Record "PTA V4 Row";
    begin
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + Row.Name;
                if Row.Other <> '' then
                    Result += '+' + Row.Other;
                Result += ',';
            until Row.Next() = 0;
    end;

    // Every call in Ops runs on its own through Codeunit.Run, so a call that raises does not end the cell.
    local procedure Cell(Shape: Text; Ans: Text; Trig: Text; Veto: Text; Ops: Text; HandlerOps: Text; Catch: Text): Text
    var
        Step: Codeunit "PTA V4 Step";
        Op: Text;
        Result: Text;
    begin
        ResetData(Trig = 'M');
        S.Init(Trig, Ans, Veto);
        S.Handler(HandlerOps, Catch);
        Commit();
        ClearLastError();
        foreach Op in Ops.Split(' ') do
            if Op <> '' then begin
                Commit();
                Step.SetUp(Shape, Op);
                if not Step.Run() then
                    S.Err(Op);
                ClearLastError();
            end;
        Result := S.Outs() + '{' + S.Trace() + '}' + Dump();
        Commit();
        Step.SetUp(Shape, 'v');
        if Step.Run() then
            Result += ' s=open'
        else
            Result += ' s=closed';
        ClearLastError();
        while Result.Contains('  ') do
            Result := Result.Replace('  ', ' ');
        exit(Result);
    end;
}
