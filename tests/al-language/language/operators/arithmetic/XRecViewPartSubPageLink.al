// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96837..96869
// local object: Validate of a field on a list part page linked to its parent page with SubPageLink
// Probe (al-runner issue 6924, runner PR 10963): a card page with a ListPart (SubPageLink to the header code), a second part with SourceTableView sorting(Val) descending. The test changes Name or Val of the first
//  or second row, or adds a row, through the test page. The OnBefore and OnAfter subscribers (by var) of Name and Val and the table trigger log view and values of xRec and Rec, and call a table procedure that reads
//  xRec. Direct_V1 and Direct_V2: Validate from code on a record with the link filter and a view, for comparison. The rows of the link: three lines of header H1, one of H2.
// Result (measured, identical on 27.5, 28.5 and 29.0): see the Expect lines.
// Not measured: a part page with SourceTableTemporary, a part that is a Card or Worksheet, other ways a part writes a field, extension-added fields on the part, a part page of a page extension.
// BC versions: 27, 28, 29

codeunit 96837 "XP Log"
{
    SingleInstance = true;

    var
        Lines: Text;

    procedure Put(Line: Text)
    begin
        if Lines <> '' then
            Lines += ' ## ';
        Lines += Line;
    end;

    procedure Take() Result: Text
    begin
        Result := Lines;
        Lines := '';
    end;
}

table 96838 "XP Hdr"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 96839 "XP Line"
{
    fields
    {
        field(1; HCode; Code[20]) { }
        field(2; LineNo; Integer) { }
        field(3; Val; Code[20])
        {
            trigger OnValidate()
            begin
                L.Put('T Val ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TVX');
            end;
        }
        field(4; Name; Text[30])
        {
            trigger OnValidate()
            begin
                L.Put('T Name ' + xRec.Snap() + ' | ' + Snap());
                ReadX('TNX');
            end;
        }
    }
    keys
    {
        key(PK; HCode, LineNo) { Clustered = true; }
        key(ByVal; Val) { }
    }

    var
        L: Codeunit "XP Log";

    procedure Snap(): Text
    begin
        exit('[' + GetFilters() + ']' + CurrentKey() + '|' + Flag(Ascending()) + Flag(MarkedOnly()) + Flag(Mark()) + '|' + Format(Count()) + '|' + HCode + '/' + Format(LineNo) + '/' + Val + '/' + Name);
    end;

    local procedure Flag(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('N');
    end;

    procedure ReadX(Tag: Text)
    begin
        L.Put(Tag + ' ' + xRec.Snap() + ' | ' + Snap());
    end;
}

page 96864 "XP Lines"
{
    PageType = ListPart;
    SourceTable = "XP Line";
    ApplicationArea = All;
    AutoSplitKey = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(HCode; Rec.HCode) { ApplicationArea = All; }
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Val; Rec.Val) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 96865 "XP Lines Desc"
{
    PageType = ListPart;
    SourceTable = "XP Line";
    ApplicationArea = All;
    SourceTableView = sorting(Val) order(descending);
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(HCode; Rec.HCode) { ApplicationArea = All; }
                field(LineNo; Rec.LineNo) { ApplicationArea = All; }
                field(Val; Rec.Val) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 96866 "XP Hdr Card"
{
    PageType = Card;
    SourceTable = "XP Hdr";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "XP Lines")
            {
                ApplicationArea = All;
                SubPageLink = HCode = field("Code");
            }
        }
    }
}

page 96867 "XP Hdr Card Desc"
{
    PageType = Card;
    SourceTable = "XP Hdr";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            part(Lines; "XP Lines Desc")
            {
                ApplicationArea = All;
                SubPageLink = HCode = field("Code");
            }
        }
    }
}

codeunit 96868 "XP Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XP Line", 'OnBeforeValidateEvent', 'Val', false, false)]
    local procedure BVal(var Rec: Record "XP Line"; var xRec: Record "XP Line"; CurrFieldNo: Integer)
    var
        L: Codeunit "XP Log";
    begin
        L.Put('SBVal ' + xRec.Snap() + ' | ' + Rec.Snap() + ' | fld=' + Format(CurrFieldNo));
        Rec.ReadX('SBValX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XP Line", 'OnAfterValidateEvent', 'Val', false, false)]
    local procedure AVal(var Rec: Record "XP Line"; var xRec: Record "XP Line"; CurrFieldNo: Integer)
    var
        L: Codeunit "XP Log";
    begin
        L.Put('SAVal ' + xRec.Snap() + ' | ' + Rec.Snap() + ' | fld=' + Format(CurrFieldNo));
        Rec.ReadX('SAValX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XP Line", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BName(var Rec: Record "XP Line"; var xRec: Record "XP Line"; CurrFieldNo: Integer)
    var
        L: Codeunit "XP Log";
    begin
        L.Put('SBName ' + xRec.Snap() + ' | ' + Rec.Snap() + ' | fld=' + Format(CurrFieldNo));
        Rec.ReadX('SBNameX');
    end;

    [EventSubscriber(ObjectType::Table, Database::"XP Line", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AName(var Rec: Record "XP Line"; var xRec: Record "XP Line"; CurrFieldNo: Integer)
    var
        L: Codeunit "XP Log";
    begin
        L.Put('SAName ' + xRec.Snap() + ' | ' + Rec.Snap() + ' | fld=' + Format(CurrFieldNo));
        Rec.ReadX('SANameX');
    end;
}

codeunit 96869 "XP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XP Log";

    local procedure ObserveLog(Text: Text)
    var
        Piece: Text;
        Line: Text;
        Part: Integer;
        Pos: Integer;
    begin
        // pieces of at most about 1000 characters, cut between log lines, so that every piece is asserted
        while Text <> '' do begin
            Pos := StrPos(Text, ' ## ');
            if Pos = 0 then begin
                Line := Text;
                Text := '';
            end else begin
                Line := CopyStr(Text, 1, Pos - 1);
                Text := CopyStr(Text, Pos + 4);
            end;
            if (Piece <> '') and (StrLen(Piece) + StrLen(Line) > 1000) then begin
                Part += 1;
                Observer.Observe('log' + Format(Part), Piece);
                Piece := '';
            end;
            if Piece <> '' then
                Piece += ' ## ';
            Piece += Line;
        end;
        Part += 1;
        Observer.Observe('log' + Format(Part), Piece);
    end;

    local procedure Seed()
    var
        H: Record "XP Hdr";
        N: Record "XP Line";
    begin
        N.DeleteAll();
        H.DeleteAll();
        H.Init();
        H."Code" := 'H1';
        H.Insert();
        H.Init();
        H."Code" := 'H2';
        H.Insert();
        AddLine('H1', 1, 'a');
        AddLine('H1', 2, 'b');
        AddLine('H1', 3, 'a');
        AddLine('H2', 1, 'a');
        Log.Take();
    end;

    local procedure AddLine(H: Code[20]; No: Integer; V: Code[20])
    var
        N: Record "XP Line";
    begin
        N.Init();
        N.HCode := H;
        N.LineNo := No;
        N.Val := V;
        N.Name := 'x';
        N.Insert();
    end;

    local procedure Collect()
    var
        N: Record "XP Line";
    begin
        ObserveLog(Log.Take());
        N.SetRange(HCode, 'H1');
        N.FindSet();
        repeat
            Observer.Observe('row' + Format(N.LineNo), N.Val + '/' + N.Name);
        until N.Next() = 0;
        Observer.Observe('count', Format(N.Count()));
    end;

    [Test]
    procedure PartModName_Plain()
    // CLAIM: on the list part with SubPageLink, Name of the first row is changed: the view (link filter, count) and values the readers see in xRec and Rec
    var
        Card: TestPage "XP Hdr Card";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('H1');
        Card.Lines.First();
        Card.Lines.Name.SetValue('n');
        Card.Close();
        Collect();
        Observer.Expect('log1', 'SBName []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/A/n | fld=4 ## SBNameX []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/A/n ## T Name []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/A/n ## TNX []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/A/n ## SAName []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/A/n | fld=4 ## SANameX []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/A/n');
        Observer.Expect('row1', 'A/n');
        Observer.Expect('row2', 'B/x');
        Observer.Expect('row3', 'A/x');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure PartModVal_Plain()
    // CLAIM: on the list part with SubPageLink, Val of the first row is changed: the view (link filter, count) and values the readers see in xRec and Rec
    var
        Card: TestPage "XP Hdr Card";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('H1');
        Card.Lines.First();
        Card.Lines.Val.SetValue('c');
        Card.Close();
        Collect();
        Observer.Expect('log1', 'SBVal []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/C/x | fld=3 ## SBValX []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/C/x ## T Val []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/C/x ## TVX []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/C/x ## SAVal []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/C/x | fld=3 ## SAValX []HCode,LineNo|YNN|3|H1/1/A/x | []HCode,LineNo|YNN|3|H1/1/C/x');
        Observer.Expect('row1', 'C/x');
        Observer.Expect('row2', 'B/x');
        Observer.Expect('row3', 'A/x');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure PartModSecond_Plain()
    // CLAIM: on the list part with SubPageLink, Name of the second row is changed: the view (link filter, count) and values the readers see in xRec and Rec
    var
        Card: TestPage "XP Hdr Card";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('H1');
        Card.Lines.First();
        Card.Lines.Next();
        Card.Lines.Name.SetValue('n');
        Card.Close();
        Collect();
        Observer.Expect('log1', 'SBName []HCode,LineNo|YNN|3|H1/2/B/x | []HCode,LineNo|YNN|3|H1/2/B/n | fld=4 ## SBNameX []HCode,LineNo|YNN|3|H1/2/B/x | []HCode,LineNo|YNN|3|H1/2/B/n ## T Name []HCode,LineNo|YNN|3|H1/2/B/x | []HCode,LineNo|YNN|3|H1/2/B/n ## TNX []HCode,LineNo|YNN|3|H1/2/B/x | []HCode,LineNo|YNN|3|H1/2/B/n ## SAName []HCode,LineNo|YNN|3|H1/2/B/x | []HCode,LineNo|YNN|3|H1/2/B/n | fld=4 ## SANameX []HCode,LineNo|YNN|3|H1/2/B/x | []HCode,LineNo|YNN|3|H1/2/B/n');
        Observer.Expect('row1', 'A/x');
        Observer.Expect('row2', 'B/n');
        Observer.Expect('row3', 'A/x');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure PartNewRow_Plain()
    // CLAIM: on the list part with SubPageLink, a new row is added: the view (link filter, count) and values the readers see in xRec and Rec
    var
        Card: TestPage "XP Hdr Card";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('H1');
        Card.Lines.First();
        Card.Lines.New();
        Card.Lines.LineNo.SetValue(9);
        Card.Lines.Name.SetValue('n');
        Card.Close();
        Collect();
        Observer.Expect('log1', 'SBName []HCode,LineNo|YNN|4|H1/9// | []HCode,LineNo|YNN|4|H1/9//n | fld=4 ## SBNameX []HCode,LineNo|YNN|4|H1/9// | []HCode,LineNo|YNN|4|H1/9//n ## T Name []HCode,LineNo|YNN|4|H1/9// | []HCode,LineNo|YNN|4|H1/9//n ## TNX []HCode,LineNo|YNN|4|H1/9// | []HCode,LineNo|YNN|4|H1/9//n ## SAName []HCode,LineNo|YNN|4|H1/9// | []HCode,LineNo|YNN|4|H1/9//n | fld=4 ## SANameX []HCode,LineNo|YNN|4|H1/9// | []HCode,LineNo|YNN|4|H1/9//n');
        Observer.Expect('row1', 'A/x');
        Observer.Expect('row2', 'B/x');
        Observer.Expect('row3', 'A/x');
        Observer.Expect('row9', '/n');
        Observer.Expect('count', '4');
        Observer.Verify();
    end;

    [Test]
    procedure PartModName_Desc()
    // CLAIM: on the list part with SubPageLink and SourceTableView sorting(Val) descending, Name of the first row is changed: the view (link filter, count) and values the readers see in xRec and Rec
    var
        Card: TestPage "XP Hdr Card Desc";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('H1');
        Card.Lines.First();
        Card.Lines.Name.SetValue('n');
        Card.Close();
        Collect();
        Observer.Expect('log1', 'SBName []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/B/n | fld=4 ## SBNameX []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/B/n ## T Name []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/B/n ## TNX []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/B/n ## SAName []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/B/n | fld=4 ## SANameX []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/B/n');
        Observer.Expect('row1', 'A/x');
        Observer.Expect('row2', 'B/n');
        Observer.Expect('row3', 'A/x');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure PartModVal_Desc()
    // CLAIM: on the list part with SubPageLink and SourceTableView sorting(Val) descending, Val of the first row is changed: the view (link filter, count) and values the readers see in xRec and Rec
    var
        Card: TestPage "XP Hdr Card Desc";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('H1');
        Card.Lines.First();
        Card.Lines.Val.SetValue('c');
        Card.Close();
        Collect();
        Observer.Expect('log1', 'SBVal []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/C/x | fld=3 ## SBValX []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/C/x ## T Val []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/C/x ## TVX []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/C/x ## SAVal []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/C/x | fld=3 ## SAValX []Val|NNN|3|H1/2/B/x | []Val|NNN|3|H1/2/C/x');
        Observer.Expect('row1', 'A/x');
        Observer.Expect('row2', 'C/x');
        Observer.Expect('row3', 'A/x');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure PartModSecond_Desc()
    // CLAIM: on the list part with SubPageLink and SourceTableView sorting(Val) descending, Name of the second row is changed: the view (link filter, count) and values the readers see in xRec and Rec
    var
        Card: TestPage "XP Hdr Card Desc";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('H1');
        Card.Lines.First();
        Card.Lines.Next();
        Card.Lines.Name.SetValue('n');
        Card.Close();
        Collect();
        Observer.Expect('log1', 'SBName []Val|NNN|3|H1/3/A/x | []Val|NNN|3|H1/3/A/n | fld=4 ## SBNameX []Val|NNN|3|H1/3/A/x | []Val|NNN|3|H1/3/A/n ## T Name []Val|NNN|3|H1/3/A/x | []Val|NNN|3|H1/3/A/n ## TNX []Val|NNN|3|H1/3/A/x | []Val|NNN|3|H1/3/A/n ## SAName []Val|NNN|3|H1/3/A/x | []Val|NNN|3|H1/3/A/n | fld=4 ## SANameX []Val|NNN|3|H1/3/A/x | []Val|NNN|3|H1/3/A/n');
        Observer.Expect('row1', 'A/x');
        Observer.Expect('row2', 'B/x');
        Observer.Expect('row3', 'A/n');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure PartNewRow_Desc()
    // CLAIM: on the list part with SubPageLink and SourceTableView sorting(Val) descending, a new row is added: the view (link filter, count) and values the readers see in xRec and Rec
    var
        Card: TestPage "XP Hdr Card Desc";
    begin
        Seed();
        Card.OpenEdit();
        Card.GoToKey('H1');
        Card.Lines.First();
        Card.Lines.New();
        Card.Lines.LineNo.SetValue(9);
        Card.Lines.Name.SetValue('n');
        Card.Close();
        Collect();
        Observer.Expect('log1', 'SBName []Val|NNN|4|H1/9// | []Val|NNN|4|H1/9//n | fld=4 ## SBNameX []Val|NNN|4|H1/9// | []Val|NNN|4|H1/9//n ## T Name []Val|NNN|4|H1/9// | []Val|NNN|4|H1/9//n ## TNX []Val|NNN|4|H1/9// | []Val|NNN|4|H1/9//n ## SAName []Val|NNN|4|H1/9// | []Val|NNN|4|H1/9//n | fld=4 ## SANameX []Val|NNN|4|H1/9// | []Val|NNN|4|H1/9//n');
        Observer.Expect('row1', 'A/x');
        Observer.Expect('row2', 'B/x');
        Observer.Expect('row3', 'A/x');
        Observer.Expect('row9', '/n');
        Observer.Expect('count', '4');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_V1()
    // CLAIM: xRec read in cell Direct_V1: the same Validate from code on the filtered record, for comparison.
    var
        N: Record "XP Line";
    begin
        Seed();
        N.SetRange(HCode, 'H1');
        N.SetRange(Val, 'a');
        N.Get('H1', 1);
        N.Validate(Name, 'n');
        Collect();
        Observer.Expect('log1', 'SBName [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/x | [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/n | fld=0 ## SBNameX [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/x | [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/n ## T Name [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/x | [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/n ## TNX [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/x | [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/n ## SAName [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/x | [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/n | fld=0 ## SANameX [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/x | [HCode: H1, Val: A]HCode,LineNo|YNN|2|H1/1/A/n');
        Observer.Expect('row1', 'A/x');
        Observer.Expect('row2', 'B/x');
        Observer.Expect('row3', 'A/x');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_V2()
    // CLAIM: xRec read in cell Direct_V2: the same Validate from code on the filtered record, for comparison.
    var
        N: Record "XP Line";
    begin
        Seed();
        N.SetRange(HCode, 'H1');
        N.SetCurrentKey(Val);
        N.Ascending(false);
        N.Mark(true);
        N.MarkedOnly(true);
        N.Get('H1', 1);
        N.Validate(Name, 'n');
        Collect();
        Observer.Expect('log1', 'SBName [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/x | [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/n | fld=0 ## SBNameX [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/x | [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/n ## T Name [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/x | [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/n ## TNX [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/x | [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/n ## SAName [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/x | [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/n | fld=0 ## SANameX [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/x | [Marked: Yes, HCode: H1]Val|NYN|0|H1/1/A/n');
        Observer.Expect('row1', 'A/x');
        Observer.Expect('row2', 'B/x');
        Observer.Expect('row3', 'A/x');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;
}
