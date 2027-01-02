// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope. When does a variable that inserted or renamed a row keep the stored spelling of its key on Modify?
// BC versions: 27, 28, 29
// Letters in the expected texts, one per cell: k = the row keeps the stored spelling, n = the row takes the assigned
//   spelling, e = the write raises.
// Not measured: BC 27 and 29 before this run, Windows, AutoIncrement tables, API pages, subpages, pageextension triggers.

// local object: its own keys and child relation are what the test measures
table 99807 "FC Buf Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
        field(3; G; Integer) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: a related row makes Rename rewrite another table
table 99808 "FC Buf Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; E; Integer) { }
        field(2; P; Text[20]) { TableRelation = "FC Buf Parent".K; }
    }
    keys
    {
        key(PK; E) { Clustered = true; }
    }
}

// local object: the other table of the steps in between
table 99809 "FC Buf Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; F; Integer) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: a Blob field changes when an Insert is sent
table 99811 "FC Buf Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
        field(2; B; Blob) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: an empty run as a step in between
codeunit 99805 "FC Buf Empty"
{
    trigger OnRun()
    begin
    end;
}

page 99808 "FC Buf Card"
{
    PageType = Card;
    SourceTable = "FC Buf Parent";

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
            field(F; Rec.F) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Alone)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    WriteRec();
                end;
            }
            action(ThenSecond)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    WriteRec();
                    Second();
                end;
            }
            action(SecondFirst)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Second();
                    WriteRec();
                end;
            }
            action(ThenOtherTable)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    O: Record "FC Buf Other";
                begin
                    WriteRec();
                    O.FindFirst();
                    O.K := CopyStr(Respelled(O.K), 1, 20);
                    O.Modify();
                end;
            }
            action(ThenModifyAll)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    W: Record "FC Buf Parent";
                begin
                    WriteRec();
                    W.SetRange(F, 2);
                    W.ModifyAll(G, 7);
                end;
            }
            action(ThenSecondThenRec)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    WriteRec();
                    Second();
                    Rec.G := 9;
                    Rec.Modify();
                end;
            }
            action(SaveAlone)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    SaveRec();
                end;
            }
            action(SaveThenSecond)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    SaveRec();
                    Second();
                end;
            }
            action(SecondThenSave)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Second();
                    SaveRec();
                end;
            }
        }
    }

    local procedure Respelled(Stored: Text): Text
    begin
        case Stored of
            'Straße':
                exit('Strasse');
            'AB':
                exit('AB ');
            'Maß':
                exit('Mass');
            'CD':
                exit('CD ');
        end;
        exit(Stored);
    end;

    local procedure WriteRec()
    begin
        Rec.K := CopyStr(Respelled(Rec.K), 1, 20);
        Rec.Modify();
    end;

    local procedure SaveRec()
    begin
        Rec.K := CopyStr(Respelled(Rec.K), 1, 20);
        CurrPage.SaveRecord();
    end;

    local procedure Second()
    var
        W: Record "FC Buf Parent";
        Other: Text;
    begin
        W.SetRange(F, 2);
        W.FindFirst();
        Other := Respelled(W.K);
        W.Reset();
        W.Get(Other);
        W.K := CopyStr(Other, 1, 20);
        W.Modify();
    end;
}

codeunit 99806 "Write Buffered Spelling"
{
    Subtype = Test;

    var
        Ref: RecordRef;
        Stored: Text;
        Other: Text;
        CellResult: Text;

    local procedure Clean()
    var
        P: Record "FC Buf Parent";
        C: Record "FC Buf Child";
        O: Record "FC Buf Other";
    begin
        C.DeleteAll();
        P.DeleteAll();
        O.DeleteAll();
    end;

    local procedure Seed(K: Text; F: Integer)
    var
        P: Record "FC Buf Parent";
    begin
        P.K := CopyStr(K, 1, 20);
        P.F := F;
        if not P.Insert() then
            Error('seed');
    end;

    local procedure SeedChild(K: Text)
    var
        C: Record "FC Buf Child";
    begin
        C.E := 1;
        C.P := CopyStr(K, 1, 20);
        if not C.Insert() then
            Error('seedchild');
    end;

    local procedure IsRefInsertOrRename(A: Text): Boolean
    begin
        exit(A in ['refinsert', 'refinsertif', 'refrename', 'refrenamechild']);
    end;

    local procedure Arrive(var V: Record "FC Buf Parent"; A: Text)
    var
        W: Record "FC Buf Parent";
        T: Record "FC Buf Parent" temporary;
    begin
        Clear(V);
        Ref.Close();
        case A of
            'get':
                begin
                    Seed(Stored, 1);
                    V.Get(Stored);
                end;
            'findset':
                begin
                    Seed(Stored, 1);
                    V.SetRange(F, 1);
                    V.FindSet();
                    V.Reset();
                end;
            'none':
                begin
                    Seed(Stored, 1);
                    V.K := CopyStr(Stored, 1, 20);
                    V.F := 1;
                end;
            'insert', 'byvalueinsert':
                begin
                    V.K := CopyStr(Stored, 1, 20);
                    V.F := 1;
                    V.Insert();
                end;
            'insertif':
                begin
                    V.K := CopyStr(Stored, 1, 20);
                    V.F := 1;
                    if V.Insert() then;
                end;
            'insertcopy':
                begin
                    W.K := CopyStr(Stored, 1, 20);
                    W.F := 1;
                    W.Insert();
                    V := W;
                end;
            'refinsert', 'refinsertif':
                begin
                    Ref.Open(Database::"FC Buf Parent");
                    Ref.Field(1).Value := Stored;
                    Ref.Field(2).Value := 1;
                    if A = 'refinsert' then
                        Ref.Insert()
                    else
                        if Ref.Insert() then;
                end;
            'ownmodify':
                begin
                    Seed(Stored, 1);
                    V.K := CopyStr(Stored, 1, 20);
                    V.F := 1;
                    V.Modify();
                end;
            'rename', 'renamechild':
                begin
                    Seed('Other', 1);
                    if A = 'renamechild' then
                        SeedChild('Other');
                    V.Get('Other');
                    V.Rename(Stored);
                end;
            'refrename', 'refrenamechild':
                begin
                    Seed('Other', 1);
                    if A = 'refrenamechild' then
                        SeedChild('Other');
                    V.Get('Other');
                    Ref.GetTable(V);
                    Ref.Rename(Stored);
                end;
            'assign', 'byvalue':
                begin
                    Seed(Stored, 1);
                    W.Get(Stored);
                    V := W;
                end;
            'copy':
                begin
                    Seed(Stored, 1);
                    W.Get(Stored);
                    V.Copy(W);
                end;
            'tempread':
                begin
                    Seed(Stored, 1);
                    W.Get(Stored);
                    T := W;
                    T.Insert();
                    T.Get(Stored);
                    V := T;
                end;
            'tempfresh':
                begin
                    Seed(Stored, 1);
                    T.K := CopyStr(Stored, 1, 20);
                    T.F := 1;
                    T.Insert();
                    T.Get(Stored);
                    V := T;
                end;
        end;
    end;

    local procedure Step(S: Text)
    var
        W: Record "FC Buf Parent";
        O: Record "FC Buf Other";
        R2: RecordRef;
        N: Integer;
    begin
        case S of
            'usedsame':
                begin
                    W.K := 'Zulu';
                    W.F := 99;
                    if W.Insert() then;
                end;
            'plainsame':
                begin
                    W.K := 'Zulu';
                    W.F := 99;
                    W.Insert();
                end;
            'usedother':
                begin
                    O.K := 'Zulu';
                    if O.Insert() then;
                end;
            'plainother':
                begin
                    O.K := 'Zulu';
                    O.Insert();
                end;
            'count':
                N := W.Count();
            'countother':
                N := O.Count();
            'isempty':
                if W.IsEmpty() then;
            'commit':
                Commit();
            'getsame':
                if W.Get(Stored) then;
            'getmiss':
                if W.Get('Nope') then;
            'getother':
                if O.Get('Nope') then;
            'findset':
                if W.FindSet() then;
            'modifyallnone':
                begin
                    W.SetRange(F, 55);
                    W.ModifyAll(F, 56);
                end;
            'deleteallnone':
                begin
                    W.SetRange(F, 55);
                    W.DeleteAll();
                end;
            'modifyallrow':
                begin
                    W.SetRange(F, 1);
                    W.ModifyAll(F, 1);
                end;
            'modifyallother':
                O.ModifyAll(F, 56);
            'run':
                Codeunit.Run(Codeunit::"FC Buf Empty");
            'deleteother':
                O.DeleteAll();
            'locktable':
                W.LockTable();
            'filter':
                W.SetRange(K, 'Zulu');
            'deletesame':
                begin
                    W.SetRange(F, 55);
                    W.DeleteAll();
                end;
            'twoplain':
                begin
                    W.K := 'Zulu';
                    W.F := 99;
                    W.Insert();
                    W.K := 'Yankee';
                    W.Insert();
                end;
            'refcount':
                begin
                    R2.Open(Database::"FC Buf Parent");
                    N := R2.Count();
                    R2.Close();
                end;
        end;
    end;

    local procedure Code1(T: Text): Text
    begin
        if T = Stored then
            exit('k');
        if T = Other then
            exit('n');
        exit('?');
    end;

    local procedure ReadBack(): Text
    var
        R: Record "FC Buf Parent";
    begin
        R.SetRange(F, 1);
        if not R.FindFirst() then
            exit('-');
        exit(Code1(R.K));
    end;

    // Result: stored spelling of the row, then the spelling left in the writing variable.
    local procedure WriteIt(var V: Record "FC Buf Parent"; A: Text; W: Text): Text
    var
        InVar: Text;
    begin
        if IsRefInsertOrRename(A) then
            if W <> 'R' then
                Ref.SetTable(V);
        case W of
            'M', 'T':
                begin
                    V.K := CopyStr(Other, 1, 20);
                    V.Modify(W = 'T');
                    InVar := V.K;
                end;
            'R':
                begin
                    if not IsRefInsertOrRename(A) then begin
                        V.K := CopyStr(Other, 1, 20);
                        Ref.GetTable(V);
                    end else
                        Ref.Field(1).Value := Other;
                    Ref.Modify();
                    InVar := Format(Ref.Field(1).Value);
                end;
            'S':
                begin
                    V.K := CopyStr(Other, 1, 20);
                    V.Modify();
                    V.K := CopyStr(Stored, 1, 20);
                    V.Modify();
                    InVar := V.K;
                end;
            'N':
                begin
                    V.Rename(Other);
                    InVar := V.K;
                end;
        end;
        exit(ReadBack() + Code1(InVar));
    end;

    local procedure Cell(A: Text; S: Text; W: Text): Text
    var
        V: Record "FC Buf Parent";
    begin
        Clean();
        Arrive(V, A);
        if A in ['byvalue', 'byvalueinsert'] then
            exit(ByValue(V, S, A, W));
        Step(S);
        exit(WriteIt(V, A, W));
    end;

    local procedure ByValue(V: Record "FC Buf Parent"; S: Text; A: Text; W: Text): Text
    begin
        Step(S);
        exit(WriteIt(V, A, W));
    end;

    local procedure SetPair(Pair: Integer)
    begin
        if Pair = 1 then begin
            Stored := 'Straße';
            Other := 'Strasse';
        end else begin
            Stored := 'AB';
            Other := 'AB ';
        end;
    end;

    local procedure StepsAfter(A: Text): Text
    var
        S: Text;
        Res: Text;
        Pair: Integer;
    begin
        for Pair := 1 to 2 do begin
            SetPair(Pair);
            foreach S in 'none,usedsame,plainsame,usedother,plainother,count,countother,isempty,commit,getsame,getmiss,getother,findset,modifyallnone,modifyallrow,modifyallother,run,deleteother,locktable,filter,deletesame,twoplain,refcount'.Split(',') do begin
                CellResult := '';
                asserterror begin
                    CellResult := Cell(A, S, 'M');
                    Error('done');
                end;
                if GetLastErrorText() = 'done' then
                    Res += CopyStr(CellResult, 1, 1)
                else
                    Res += 'e';
            end;
            Res += ' ';
        end;
        exit(Res);
    end;

    local procedure Check(Observed: Text; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('result', Observed);
        Observer.Expect('result', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure PlainInsertKeepsOnceItIsSent()
    begin
        Check(StepsAfter('insert'), 'nknnnknkkkknkkennnnnknk nknnnknkkkknkkennnnnknk ');
    end;

    [Test]
    procedure RecordRefPlainInsertKeepsOnceItIsSent()
    begin
        Check(StepsAfter('refinsert'), 'nknnnknkkkknkkennnnnknk nknnnknkkkknkkennnnnknk ');
    end;

    [Test]
    procedure ACopyOfAPlainInsertKeepsOnceItIsSent()
    begin
        Check(StepsAfter('insertcopy'), 'nknnnknkkkknkkennnnnknk nknnnknkkkknkkennnnnknk ');
        Check(StepsAfter('byvalueinsert'), 'nknnnknkkkknkkennnnnknk nknnnknkkkknkkennnnnknk ');
    end;

    [Test]
    procedure PlainInsertKeepsAfterDeleteAllOfNoRow()
    var
        Res: Text;
        Pair: Integer;
    begin
        for Pair := 1 to 2 do begin
            SetPair(Pair);
            Res += CopyStr(Cell('insert', 'deleteallnone', 'M'), 1, 1);
        end;
        Check(Res, 'kk');
    end;

    [Test]
    procedure EveryWriteByArrival()
    var
        A: Text;
        W: Text;
        Line: Text;
        Res: Text;
        Pair: Integer;
    begin
        for Pair := 1 to 2 do begin
            SetPair(Pair);
            foreach A in 'get,findset,none,insert,byvalueinsert,insertif,insertcopy,refinsert,refinsertif,ownmodify,rename,renamechild,refrename,refrenamechild,assign,byvalue,copy,tempread,tempfresh'.Split(',') do begin
                Line := '';
                foreach W in 'M,T,R,S,N'.Split(',') do
                    Line += Cell(A, 'none', W) + '.';
                case Line of
                    'kn.kn.kn.kk.nn.':
                        Res += 'K';
                    'nn.nn.nn.nk.nn.':
                        Res += 'N';
                    else
                        Res += '[' + A + ' ' + Line + ']';
                end;
            end;
            Res += ' ';
        end;
        Check(Res, 'KKNNNKNNKKKKKKKKKKN KKNNNKNNKKKKKKKKKKN ');
    end;

    [Test]
    procedure WriteAfterModifyAllOfTheRowRaises()
    var
        V: Record "FC Buf Parent";
    begin
        SetPair(1);
        Clean();
        Arrive(V, 'get');
        Step('modifyallrow');
        V.K := CopyStr(Other, 1, 20);
        asserterror V.Modify();
        Check(GetLastErrorText(), 'Sorry, we just updated this page. Reopen it, and try again.');
    end;

    [Test]
    procedure ACaseDifferenceIsAnotherKey()
    var
        V: Record "FC Buf Parent";
        Res: Text;
    begin
        Stored := 'abc';
        Other := 'ABC';
        Clean();
        Arrive(V, 'get');
        V.K := CopyStr(Other, 1, 20);
        if V.Modify() then
            Res := 'modified '
        else
            Res := 'notfound ';
        Res += ReadBack() + ' ';
        Clean();
        Arrive(V, 'get');
        V.Rename(Other);
        Res += ReadBack();
        Check(Res, 'notfound k n');
    end;

    [Test]
    procedure PlainInsertWithABlobFieldKeeps()
    var
        B: Record "FC Buf Blob";
        Reader: Record "FC Buf Blob";
    begin
        Stored := 'Straße';
        Other := 'Strasse';
        B.DeleteAll();
        B.K := CopyStr(Stored, 1, 20);
        B.Insert();
        B.K := CopyStr(Other, 1, 20);
        B.Modify();
        Reader.FindFirst();
        Check(Code1(Reader.K), 'k');
    end;

    local procedure StoredOf(F: Integer; AsStored: Text; AsOther: Text): Text
    var
        R: Record "FC Buf Parent";
    begin
        R.SetRange(F, F);
        R.FindFirst();
        Stored := AsStored;
        Other := AsOther;
        exit(Code1(R.K));
    end;

    // control spelling after the action, row 1, row 2, then both rows after OK
    local procedure PageCell(Act: Text; S1: Text; O1: Text; S2: Text; O2: Text): Text
    var
        O: Record "FC Buf Other";
        CP: TestPage "FC Buf Card";
        Res: Text;
    begin
        Clean();
        Seed(S1, 1);
        Seed(S2, 2);
        O.K := CopyStr(S2, 1, 20);
        O.Insert();
        CP.OpenEdit();
        CP.GoToKey(S1);
        case Act of
            'alone':
                CP.Alone.Invoke();
            'second':
                CP.ThenSecond.Invoke();
            'secondfirst':
                CP.SecondFirst.Invoke();
            'othertable':
                CP.ThenOtherTable.Invoke();
            'modifyall':
                CP.ThenModifyAll.Invoke();
            'secondrec':
                CP.ThenSecondThenRec.Invoke();
            'savealone':
                CP.SaveAlone.Invoke();
            'savesecond':
                CP.SaveThenSecond.Invoke();
            'secondsave':
                CP.SecondThenSave.Invoke();
        end;
        Stored := S1;
        Other := O1;
        Res := Code1(CP.K.Value);
        Res += StoredOf(1, S1, O1) + StoredOf(2, S2, O2);
        CP.OK().Invoke();
        Res += StoredOf(1, S1, O1) + StoredOf(2, S2, O2);
        O.FindFirst();
        Stored := S2;
        Other := O2;
        exit(Res + Code1(O.K));
    end;

    local procedure PageRow(Act: Text): Text
    begin
        exit(
          PageCell(Act, 'Straße', 'Strasse', 'Maß', 'Mass') + ' ' + PageCell(Act, 'Straße', 'Strasse', 'CD', 'CD ') + ' ' +
          PageCell(Act, 'AB', 'AB ', 'Maß', 'Mass') + ' ' + PageCell(Act, 'AB', 'AB ', 'CD', 'CD '));
    end;

    [Test]
    procedure PageActionModifyThenAnotherRecord()
    var
        Act: Text;
        Res: Text;
    begin
        foreach Act in 'alone,second,secondfirst,othertable,modifyall,secondrec'.Split(',') do
            Res += Act + '=' + PageRow(Act) + ';';
        Check(Res,
          'alone=kkkkkk kkkkkk kkkkkk kkkkkk;second=kkkkkk kkkkkk kkkkkk kkkkkk;secondfirst=kkkkkk kkkkkk kkkkkk kkkkkk;' +
          'othertable=kkkkkk kkkkkk kkkkkk kkkkkk;modifyall=kkkkkk kkkkkk kkkkkk kkkkkk;secondrec=kkkkkk kkkkkk kkkkkk kkkkkk;');
    end;

    [Test]
    procedure PageActionSaveRecordThenAnotherRecord()
    var
        Act: Text;
        Res: Text;
    begin
        foreach Act in 'savealone,savesecond,secondsave'.Split(',') do
            Res += Act + '=' + PageRow(Act) + ';';
        Check(Res,
          'savealone=nkkkkk nkkkkk nkkkkk nkkkkk;savesecond=nkkkkk nkkkkk nkkkkk nkkkkk;secondsave=nkkkkk nkkkkk nkkkkk nkkkkk;');
    end;
}
