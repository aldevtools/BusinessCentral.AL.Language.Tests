// Area: an XmlPort table element whose OnAfterGetRecord marks rows and sets MarkedOnly(true), or changes the company of
//   the element's record (export). Fixtures used: Probe Observer (codeunit 69160); tables and the codeunit "REC FG1
//   R10M Set" below (copies of those of RECFG1ElementRows.Codeunit.al). Writes the Company row 'REC FG1 R10 OTHER'. Measured:
//   - MarkedOnly(true): the walk reads the marked rows from the position the record has then. With no marked row it reads
//     no further row.
//   - ChangeCompany to another company: the walk reads that company's rows from the position. ChangeCompany back to the
//     session company before the trigger ends: the walk reads the session company's rows.
// Test names: rule or body _ element position. Cell names as in RECFG1ElementRows.Codeunit.al; body: MarkTwo, MarkStay,
//   MarkAhead, OnlyNone (MarkedOnly with no mark), CompOth (other company), CompBack (other and back), CompOthGet (other,
//   then Get(25) there). Rows of the other company: Id 15, 25, 35, 45; Val 6, 8, 5, 7; Flag is false in row 25.
// The value: as in RECFG1ElementRows.Codeunit.al.
// BC versions: each value was measured equal on 28.5 and 29.0; the asserted form runs on 28.5 (standalone app).

table 63349 "REC FG1 R10M Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentId; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Val; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(K2; Val) { }
    }
}

table 63388 "REC FG1 R10M Par"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 63389 "REC FG1 R10M Blob"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63339 "REC FG1 R10M Set"
{
    SingleInstance = true;

    var
        A: Record "REC FG1 R10M Row";
        B: Record "REC FG1 R10M Row";
        Dirty: Boolean;
        Calls: Integer;
        Seen: Text;

    procedure Reset(Parents: Integer; FalseRow: Integer)
    var
        R: Record "REC FG1 R10M Row";
        P: Record "REC FG1 R10M Par";
        I: Integer;
    begin
        if Dirty then begin
            A.FilterGroup(1);
            A.SetRange(Id, 0, 1000);
            A.SetRange(Id);
            A.SetRange(Flag);
            A.FilterGroup(0);
            Dirty := false;
        end;
        R.DeleteAll();
        P.DeleteAll();
        for I := 1 to 4 do
            Row(R, I * 10, I <> FalseRow, Val(I));
        for I := 1 to Parents do begin
            P.Id := I;
            P.Insert();
        end;
        Calls := 0;
        Seen := '';
    end;

    procedure Val(I: Integer): Integer
    begin
        case I of
            1:
                exit(2);
            2:
                exit(4);
            3:
                exit(1);
            4:
                exit(3);
        end;
    end;

    local procedure Row(var R: Record "REC FG1 R10M Row"; Id: Integer; Flag: Boolean; V: Integer)
    begin
        R.Init();
        R.Id := Id;
        R.ParentId := 1;
        R.Flag := Flag;
        R.Val := V;
        R.Insert();
    end;

    procedure Start(Which: Text)
    begin
        if Which = 'Back' then begin
            A.FilterGroup(1);
            A.SetRange(Flag, true);
            A.FilterGroup(0);
            Dirty := true;
        end;
    end;

    // a second variable makes the first set
    procedure OtherSets()
    begin
        B.FilterGroup(1);
        B.SetRange(Flag, true);
        B.FilterGroup(0);
        Dirty := true;
    end;

    // the variable that holds the set takes it back
    procedure HolderTakesBack()
    begin
        A.FilterGroup(1);
        A.SetRange(Flag);
        A.FilterGroup(0);
    end;

    procedure MarkDirty()
    begin
        Dirty := true;
    end;

    procedure CallNo(): Integer
    begin
        Calls += 1;
        if Calls > 30 then
            Error('LOOP %1', CopyStr(Seen, 1, 300));
        exit(Calls);
    end;

    procedure Add(T: Text)
    begin
        Seen += T + ' ';
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Document(var Blob: Record "REC FG1 R10M Blob" temporary): Text
    var
        InS: InStream;
        Line: Text;
        Doc: Text;
        Tab: Text[1];
    begin
        Tab[1] := 9;
        Blob.Data.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Line := DelChr(Line, '<>', ' ' + Tab);
            if (Line <> '') and (StrPos(Line, '<?xml') = 0) then
                Doc += Line;
        end;
        Doc := Doc.Replace('<R>', '').Replace('</R>', '').Replace('<R />', '').Replace('<A />', '').Replace('<A></A>', '');
        Doc := Doc.Replace('<P>', '{').Replace('</P>', '}').Replace('<K>', 'p').Replace('</K>', ':');
        Doc := Doc.Replace('<C>', '[').Replace('</C>', ']').Replace('<C />', '[]');
        exit(Doc.Replace('<I>', '').Replace('</I>', '').Replace('<V>', ',').Replace('</V>', ''));
    end;
}


xmlport 63371 "REC FG1 R10M Text OO MC"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R10M Row")
            {
                MinOccurs = Once;
                MaxOccurs = Once;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10M Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10M Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10M Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10M Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R10M Set";
        Cur: Integer;
    begin
        case Body of
            'MarkTwo':
                begin
                    Cur := C.Id;
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'MarkStay':
                begin
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                end;
            'MarkAhead':
                begin
                    Cur := C.Id;
                    C.Get(30);
                    C.Mark(true);
                    C.Get(40);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'OnlyNone':
                C.MarkedOnly(true);
            'CompOth':
                C.ChangeCompany('REC FG1 R10 OTHER');
            'CompBack':
                begin
                    C.ChangeCompany('REC FG1 R10 OTHER');
                    C.ChangeCompany(CompanyName());
                end;
            'CompOthGet':
                begin
                    C.ChangeCompany('REC FG1 R10 OTHER');
                    if C.Get(25) then;
                end;
        end;
    end;
}

xmlport 63372 "REC FG1 R10M Text OU MC"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(C; "REC FG1 R10M Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10M Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10M Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10M Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10M Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R10M Set";
        Cur: Integer;
    begin
        case Body of
            'MarkTwo':
                begin
                    Cur := C.Id;
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'MarkStay':
                begin
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                end;
            'MarkAhead':
                begin
                    Cur := C.Id;
                    C.Get(30);
                    C.Mark(true);
                    C.Get(40);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'OnlyNone':
                C.MarkedOnly(true);
            'CompOth':
                C.ChangeCompany('REC FG1 R10 OTHER');
            'CompBack':
                begin
                    C.ChangeCompany('REC FG1 R10 OTHER');
                    C.ChangeCompany(CompanyName());
                end;
            'CompOthGet':
                begin
                    C.ChangeCompany('REC FG1 R10 OTHER');
                    if C.Get(25) then;
                end;
        end;
    end;
}

xmlport 63373 "REC FG1 R10M TabNL OU MC"
{
    Direction = Export;
    UseRequestPage = false;
    Encoding = UTF8;
    schema
    {
        textelement(R)
        {
            tableelement(P; "REC FG1 R10M Par")
            {
                fieldelement(K; P.Id) { }
                tableelement(C; "REC FG1 R10M Row")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                fieldelement(I; C.Id) { }
                fieldelement(V; C.Val) { }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10M Set";
                begin
                    S.Add('row' + Format(C.Id));
                    if S.CallNo() = AtCall then begin
                        Change();
                        Move();
                    end;
                end;
            }
            textelement(A)
            {
                trigger OnBeforePassVariable()
                var
                    S: Codeunit "REC FG1 R10M Set";
                begin
                    S.Add('after' + Snap() + '(' + C.GetFilters() + '|' + C.CurrentKey() + '|' + Format(C.Ascending()) + ')');
                end;
            }

                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 R10M Set";
                begin
                    S.Add('par' + Format(P.Id) + '/' + Format(C.Id));
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    var
        S: Codeunit "REC FG1 R10M Set";
    begin
        S.Add('post' + Snap());
    end;

    var
        Body: Text;
        SetChange: Text;
        PassAt: Integer;
        DoBreak: Boolean;
        AtCall: Integer;

    procedure Setup(NewBody: Text; NewChange: Text; NewPass: Integer; NewBreak: Boolean; NewAtCall: Integer)
    begin
        Body := NewBody;
        SetChange := NewChange;
        PassAt := NewPass;
        DoBreak := NewBreak;
        AtCall := NewAtCall;
    end;

    local procedure Snap(): Text
    begin
        exit(StrSubstNo('%1.%2.%3.%4', C.Id, C.ParentId, Format(C.Flag, 0, 2), C.Val));
    end;

    local procedure Change()
    var
        S: Codeunit "REC FG1 R10M Set";
    begin
        case SetChange of
            'First':
                S.OtherSets();
            'Back':
                S.HolderTakesBack();
            'Own':
                begin
                    C.FilterGroup(1);
                    C.SetRange(Flag, true);
                    C.FilterGroup(0);
                    S.MarkDirty();
                end;
        end;
    end;

    local procedure Move()
    var
        S: Codeunit "REC FG1 R10M Set";
        Cur: Integer;
    begin
        case Body of
            'MarkTwo':
                begin
                    Cur := C.Id;
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'MarkStay':
                begin
                    C.Mark(true);
                    C.Get(30);
                    C.Mark(true);
                    C.MarkedOnly(true);
                end;
            'MarkAhead':
                begin
                    Cur := C.Id;
                    C.Get(30);
                    C.Mark(true);
                    C.Get(40);
                    C.Mark(true);
                    C.MarkedOnly(true);
                    C.Get(Cur);
                end;
            'OnlyNone':
                C.MarkedOnly(true);
            'CompOth':
                C.ChangeCompany('REC FG1 R10 OTHER');
            'CompBack':
                begin
                    C.ChangeCompany('REC FG1 R10 OTHER');
                    C.ChangeCompany(CompanyName());
                end;
            'CompOthGet':
                begin
                    C.ChangeCompany('REC FG1 R10 OTHER');
                    if C.Get(25) then;
                end;
        end;
    end;
}

codeunit 63345 "REC FG1 R10M Company Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Company_CompBack_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_db_CompBack_No_p0_b0_at1', RunTabNLOU('CompBack', 1), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}');
        Check(Observer, 'TabNL_OU_db_CompBack_No_p0_b0_at2', RunTabNLOU('CompBack', 2), 'par1/0 row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #{p1:[10,2][20,4][30,1][40,3]}');
        Observer.Verify();
    end;

    [Test]
    procedure Company_CompBack_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_db_CompBack_No_p0_b0_at1', RunTextOO('CompBack', 1), 'row10 after20.1.0.4(|Id|Yes) post20.1.0.4 #[10,2]');
        Check(Observer, 'Text_OU_db_CompBack_No_p0_b0_at1', RunTextOU('CompBack', 1), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][30,1][40,3]');
        Check(Observer, 'Text_OU_db_CompBack_No_p0_b0_at2', RunTextOU('CompBack', 2), 'row10 row20 row30 row40 after40.1.1.3(|Id|Yes) post40.1.1.3 #[10,2][20,4][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Company_CompOthGet_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_db_CompOthGet_No_p0_b0_at1', RunTabNLOU('CompOthGet', 1), 'par1/0 row10 row35 row45 after45.1.1.7(|Id|Yes) post45.1.1.7 #{p1:[25,8][35,5][45,7]}');
        Check(Observer, 'TabNL_OU_db_CompOthGet_No_p0_b0_at2', RunTabNLOU('CompOthGet', 2), 'par1/0 row10 row20 row35 row45 after45.1.1.7(|Id|Yes) post45.1.1.7 #{p1:[10,2][25,8][35,5][45,7]}');
        Observer.Verify();
    end;

    [Test]
    procedure Company_CompOthGet_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_db_CompOthGet_No_p0_b0_at1', RunTextOO('CompOthGet', 1), 'row10 after35.1.1.5(|Id|Yes) post35.1.1.5 #[25,8]');
        Check(Observer, 'Text_OU_db_CompOthGet_No_p0_b0_at1', RunTextOU('CompOthGet', 1), 'row10 row35 row45 after45.1.1.7(|Id|Yes) post45.1.1.7 #[25,8][35,5][45,7]');
        Check(Observer, 'Text_OU_db_CompOthGet_No_p0_b0_at2', RunTextOU('CompOthGet', 2), 'row10 row20 row35 row45 after45.1.1.7(|Id|Yes) post45.1.1.7 #[10,2][25,8][35,5][45,7]');
        Observer.Verify();
    end;

    [Test]
    procedure Company_CompOth_TabNL()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'TabNL_OU_db_CompOth_No_p0_b0_at1', RunTabNLOU('CompOth', 1), 'par1/0 row10 row15 row25 row35 row45 after45.1.1.7(|Id|Yes) post45.1.1.7 #{p1:[10,2][15,6][25,8][35,5][45,7]}');
        Check(Observer, 'TabNL_OU_db_CompOth_No_p0_b0_at2', RunTabNLOU('CompOth', 2), 'par1/0 row10 row20 row25 row35 row45 after45.1.1.7(|Id|Yes) post45.1.1.7 #{p1:[10,2][20,4][25,8][35,5][45,7]}');
        Observer.Verify();
    end;

    [Test]
    procedure Company_CompOth_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_db_CompOth_No_p0_b0_at1', RunTextOO('CompOth', 1), 'row10 after15.1.1.6(|Id|Yes) post15.1.1.6 #[10,2]');
        Check(Observer, 'Text_OU_db_CompOth_No_p0_b0_at1', RunTextOU('CompOth', 1), 'row10 row15 row25 row35 row45 after45.1.1.7(|Id|Yes) post45.1.1.7 #[10,2][15,6][25,8][35,5][45,7]');
        Check(Observer, 'Text_OU_db_CompOth_No_p0_b0_at2', RunTextOU('CompOth', 2), 'row10 row20 row25 row35 row45 after45.1.1.7(|Id|Yes) post45.1.1.7 #[10,2][20,4][25,8][35,5][45,7]');
        Observer.Verify();
    end;

    [Test]
    procedure Marks_MarkAhead_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_db_MarkAhead_No_p0_b0_at1', RunTextOO('MarkAhead', 1), 'row10 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #[10,2]');
        Check(Observer, 'Text_OU_db_MarkAhead_No_p0_b0_at1', RunTextOU('MarkAhead', 1), 'row10 row30 row40 after40.1.1.3(Marked: Yes|Id|Yes) post40.1.1.3 #[10,2][30,1][40,3]');
        Check(Observer, 'Text_OU_db_MarkAhead_No_p0_b0_at2', RunTextOU('MarkAhead', 2), 'row10 row20 row30 row40 after40.1.1.3(Marked: Yes|Id|Yes) post40.1.1.3 #[10,2][20,4][30,1][40,3]');
        Observer.Verify();
    end;

    [Test]
    procedure Marks_MarkStay_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_db_MarkStay_No_p0_b0_at1', RunTextOO('MarkStay', 1), 'row10 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_OU_db_MarkStay_No_p0_b0_at1', RunTextOU('MarkStay', 1), 'row10 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #[30,1]');
        Check(Observer, 'Text_OU_db_MarkStay_No_p0_b0_at2', RunTextOU('MarkStay', 2), 'row10 row20 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #[10,2][30,1]');
        Observer.Verify();
    end;

    [Test]
    procedure Marks_MarkTwo_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OU_db_MarkTwo_No_p0_b0_at2', RunTextOU('MarkTwo', 2), 'row10 row20 row30 after30.1.1.1(Marked: Yes|Id|Yes) post30.1.1.1 #[10,2][20,4][30,1]');
        Observer.Verify();
    end;

    [Test]
    procedure Marks_OnlyNone_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Check(Observer, 'Text_OO_db_OnlyNone_No_p0_b0_at1', RunTextOO('OnlyNone', 1), 'row10 after10.1.1.2(Marked: Yes|Id|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_OU_db_OnlyNone_No_p0_b0_at1', RunTextOU('OnlyNone', 1), 'row10 after10.1.1.2(Marked: Yes|Id|Yes) post10.1.1.2 #[10,2]');
        Check(Observer, 'Text_OU_db_OnlyNone_No_p0_b0_at2', RunTextOU('OnlyNone', 2), 'row10 row20 after20.1.0.4(Marked: Yes|Id|Yes) post20.1.0.4 #[10,2][20,4]');
        Observer.Verify();
    end;

    local procedure RunTextOO(Body: Text; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10M Set";
        V: XmlPort "REC FG1 R10M Text OO MC";
        Blob: Record "REC FG1 R10M Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        if CopyStr(Body, 1, 4) = 'Comp' then
            SeedOtherCompany();
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, 'No', 0, false, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTextOU(Body: Text; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10M Set";
        V: XmlPort "REC FG1 R10M Text OU MC";
        Blob: Record "REC FG1 R10M Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        if CopyStr(Body, 1, 4) = 'Comp' then
            SeedOtherCompany();
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, 'No', 0, false, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure RunTabNLOU(Body: Text; AtCall: Integer): Text
    var
        S: Codeunit "REC FG1 R10M Set";
        V: XmlPort "REC FG1 R10M TabNL OU MC";
        Blob: Record "REC FG1 R10M Blob" temporary;
        Os: OutStream;
    begin
        S.Reset(1, 2);
        if CopyStr(Body, 1, 4) = 'Comp' then
            SeedOtherCompany();
        Blob.Data.CreateOutStream(Os);
        V.Setup(Body, 'No', 0, false, AtCall);
        V.SetDestination(Os);
        V.Export();
        exit(S.Result() + '#' + S.Document(Blob));
    end;

    local procedure SeedOtherCompany()
    var
        R: Record "REC FG1 R10M Row";
        Company: Record Company;
    begin
        if not Company.Get('REC FG1 R10 OTHER') then begin
            Company.Init();
            Company.Name := 'REC FG1 R10 OTHER';
            Company.Insert();
        end;
        R.ChangeCompany('REC FG1 R10 OTHER');
        R.DeleteAll();
        OtherRow(R, 15, true, 6);
        OtherRow(R, 25, false, 8);
        OtherRow(R, 35, true, 5);
        OtherRow(R, 45, true, 7);
    end;

    local procedure OtherRow(var R: Record "REC FG1 R10M Row"; Id: Integer; Flag: Boolean; Val: Integer)
    begin
        R.Init();
        R.Id := Id;
        R.ParentId := 1;
        R.Flag := Flag;
        R.Val := Val;
        R.Insert();
    end;

    local procedure Check(var Observer: Codeunit "Probe Observer"; CellName: Text; Got: Text; Want: Text)
    begin
        Observer.Observe(CellName, Got);
        Observer.Expect(CellName, Want);
    end;
}
