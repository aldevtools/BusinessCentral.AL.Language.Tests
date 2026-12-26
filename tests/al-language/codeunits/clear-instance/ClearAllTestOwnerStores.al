// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "CTO Entry", "CTO Line", "CTO Fmt", "CTO Leaf", "CTO Same Temp Store" and
//   "CTO TN Store" (ClearAllTempStoreObjects.al and ClearAllTempStoreTableNoStore.al); the "CTW ..." objects of these files
// Probe: written against BC 28.5 (al-runner issue 11920), observed first, then asserted. BC versions: 27, 28, 29
// Facts: ClearAll() in a test codeunit does to a codeunit held in a global what it does in an owner that is a plain,
//   Subtype Normal, TableNo or SingleInstance codeunit.
//   - The held codeunit stays the same instance. Every temporary record in it (also in arrays and nested codeunits)
//     keeps its rows and loses filters, marks, current key, descending order and record buffer. The next test method
//     sees that state.
//   - Everything else goes back to its default: scalars, lists, dictionaries, arrays, record filters and buffer,
//     codeunit array elements, RecordId, DateFormula, ErrorInfo, JsonToken, Notification, Variant, OutStream, query
//     filter, TextBuilder. RecordRef variables and RecordRef arrays are closed. Labels keep their text.
//   - A nested SingleInstance codeunit is not touched.
//   - A second holder (local, second global, setter, interface) sees the same reset. Clear() of the first variable
//     gives it a new instance; the other holder keeps the rows.
// Page variables, report variables, an open Dialog and ClearAll in a handler: ClearAllVariableTests.al and
//   ClearAllHandlerTests.al. Not measured: a page or report as owner, ClearAll while the store runs.
// Stores, one per group of global kinds.

table 62600 "CTW Setup"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; Val; Integer) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

table 62603 "CTW Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; Content; Blob) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

page 62600 "CTW Page"
{
    PageType = Card;
    SourceTable = "CTW Setup";

    layout
    {
        area(Content)
        {
            field(K; Rec.K) { ApplicationArea = All; }
        }
    }
}

report 62600 "CTW Report"
{
    ProcessingOnly = true;
}

query 62600 "CTW Query"
{
    elements
    {
        dataitem(S; "CTW Setup")
        {
            column(K; K) { }
        }
    }
}

interface "CTW IState"
{
    procedure State(): Text;
}

codeunit 62612 "CTW Assert"
{
    var
        LastErrorText: Text;
        AreEqualFailedMsg: Label 'Assert.AreEqual failed. %1 %2 %3', Locked = true;
        WrongErrorCodeErr: Label 'Wrong error code %1', Comment = '%1 = code', Locked = true;
        AllObj: Record AllObjWithCaption;
        IsCantFindError: Boolean;
        RecordsList: TextBuilder;

    procedure AreEqual(Expected: Variant; Actual: Variant; Msg: Text)
    begin
        if Format(Expected) <> Format(Actual) then
            Error(AreEqualFailedMsg, Expected, Actual, Msg);
    end;
}

codeunit 62600 "CTW Plain Sub"
{
    var
        TempSub: Record "CTO Entry" temporary;
        N: Integer;

    procedure Fill()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempSub.Reset();
        TempSub.DeleteAll();
        Fmt.FillEntry(TempSub, 2);
        Fmt.DirtyEntry(TempSub);
        N := 4;
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('[' + Fmt.EntryState(TempSub) + ' n=' + Format(N) + ']');
    end;
}

codeunit 62601 "CTW SI A"
{
    SingleInstance = true;

    var
        TempSub: Record "CTO Entry" temporary;
        N: Integer;

    procedure Fill()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempSub.Reset();
        TempSub.DeleteAll();
        Fmt.FillEntry(TempSub, 2);
        Fmt.DirtyEntry(TempSub);
        N := 4;
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('[' + Fmt.EntryState(TempSub) + ' n=' + Format(N) + ']');
    end;
}

codeunit 62602 "CTW SI B"
{
    SingleInstance = true;

    var
        TempSub: Record "CTO Entry" temporary;
        N: Integer;

    procedure Fill()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempSub.Reset();
        TempSub.DeleteAll();
        Fmt.FillEntry(TempSub, 2);
        Fmt.DirtyEntry(TempSub);
        N := 4;
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('[' + Fmt.EntryState(TempSub) + ' n=' + Format(N) + ']');
    end;
}

codeunit 62603 "CTW Via"
{
    var
        Si: Codeunit "CTW SI B";
        N: Integer;

    procedure Fill()
    begin
        Si.Fill();
        N := 3;
    end;

    procedure State(): Text
    begin
        exit('[n=' + Format(N) + ' si=' + Si.State() + ']');
    end;
}

codeunit 62604 "CTW Inserter"
{
    procedure Add(var T: Record "CTO Entry" temporary)
    begin
        T.Init();
        T."Entry No." := 20;
        T.Txt := 'VAR';
        T.Insert();
    end;
}

codeunit 62605 "CTW TN Sub"
{
    TableNo = "CTO Entry";

    var
        TempSub: Record "CTO Entry" temporary;
        N: Integer;

    procedure Fill()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempSub.Reset();
        TempSub.DeleteAll();
        Fmt.FillEntry(TempSub, 2);
        Fmt.DirtyEntry(TempSub);
        N := 4;
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('[' + Fmt.EntryState(TempSub) + ' n=' + Format(N) + ']');
    end;
}

codeunit 62606 "CTW Cyc"
{
    var
        TempSub: Record "CTO Entry" temporary;
        N: Integer;
        Nxt: Codeunit "CTW Cyc";

    procedure Fill()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempSub.Reset();
        TempSub.DeleteAll();
        Fmt.FillEntry(TempSub, 2);
        Fmt.DirtyEntry(TempSub);
        N := 4;
        Nxt.SetN(7);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('[' + Fmt.EntryState(TempSub) + ' n=' + Format(N) + ' nxt=' + Format(Nxt.GetN()) + ']');
    end;

    procedure SetN(NewN: Integer)
    begin
        N := NewN;
    end;

    procedure GetN(): Integer
    begin
        exit(N);
    end;
}

codeunit 62608 "CTW D1"
{
    var
        Down: Codeunit "CTW D2";
        N: Integer;

    procedure Fill()
    begin
        Down.Fill();
        N := 1;
    end;

    procedure State(): Text
    begin
        exit('[n=' + Format(N) + Down.State() + ']');
    end;
}

codeunit 62609 "CTW D2"
{
    var
        Down: Codeunit "CTW D3";
        N: Integer;

    procedure Fill()
    begin
        Down.Fill();
        N := 2;
    end;

    procedure State(): Text
    begin
        exit('[n=' + Format(N) + Down.State() + ']');
    end;
}

codeunit 62610 "CTW D3"
{
    var
        Down: Codeunit "CTW D4";
        N: Integer;

    procedure Fill()
    begin
        Down.Fill();
        N := 3;
    end;

    procedure State(): Text
    begin
        exit('[n=' + Format(N) + Down.State() + ']');
    end;
}

codeunit 62611 "CTW D4"
{
    var
        TempSub: Record "CTO Entry" temporary;
        N: Integer;

    procedure Fill()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempSub.Reset();
        TempSub.DeleteAll();
        Fmt.FillEntry(TempSub, 2);
        Fmt.DirtyEntry(TempSub);
        N := 4;
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('[' + Fmt.EntryState(TempSub) + ' n=' + Format(N) + ']');
    end;
}

codeunit 62613 "CTW A Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']');
    end;

    procedure InsertByOther()
    var
        Ins: Codeunit "CTW Inserter";
    begin
        Ins.Add(TempEntry);
    end;
}

codeunit 62614 "CTW C Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        LblC: Label 'cmt', Comment = 'a comment';
        LblL: Label 'lck', Locked = true;
        LblM: Label 'max', MaxLength = 10;
        LblCL: Label 'cl', Comment = 'c', Locked = true;
        LblP: Label 'plain';

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' lbl=' + LblC + ',' + LblL + ',' + LblM + ',' + LblCL + ',' + LblP);
    end;
}

codeunit 62615 "CTW D Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        Sub: Codeunit "CTW Plain Sub";
        Num: Integer;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Sub.Fill();
        Num := 5;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' sub=' + Sub.State() + ' num=' + Format(Num));
    end;
}

codeunit 62616 "CTW E1 Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        Si: Codeunit "CTW SI A";
        Num: Integer;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Si.Fill();
        Num := 5;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
        Fresh: Codeunit "CTW SI A";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' si=' + Si.State() + ' fresh=' + Fresh.State() + ' num=' + Format(Num));
    end;
}

codeunit 62617 "CTW E2 Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        Via: Codeunit "CTW Via";
        Num: Integer;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Via.Fill();
        Num := 5;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
        Fresh: Codeunit "CTW SI B";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' via=' + Via.State() + ' fresh=' + Fresh.State() + ' num=' + Format(Num));
    end;
}

codeunit 62618 "CTW F Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        LiC: List of [Code[20]];
        LiI: List of [Integer];
        LiD: List of [Decimal];
        DiT: Dictionary of [Text, Text];
        DiL: Dictionary of [Integer, List of [Text]];

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
        Inner: List of [Text];
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Clear(LiC);
        Clear(LiI);
        Clear(LiD);
        Clear(DiT);
        Clear(DiL);
        LiC.Add('A');
        LiI.Add(1);
        LiD.Add(1.5);
        DiT.Add('k', 'v');
        Inner.Add('x');
        DiL.Add(1, Inner);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' li=' + Format(LiC.Count()) + ',' + Format(LiI.Count()) + ',' + Format(LiD.Count()) + ',' + Format(DiT.Count()) + ',' + Format(DiL.Count()));
    end;
}

codeunit 62619 "CTW G Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        Dec: array[3] of Decimal;
        Cod: array[3] of Code[10];
        Bol: array[3] of Boolean;
        Txt: array[3] of Text[10];
        RecArr: array[2] of Record "CTO Line";
        TempArr: array[2] of Record "CTO Entry" temporary;
        I22: array[2, 2] of Integer;
        CuArr: array[2] of Codeunit "CTO Leaf";

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Dec[2] := 1.5;
        Cod[2] := 'ABC';
        Bol[2] := true;
        Txt[2] := 'txt';
        RecArr[2].SetRange(Qty, 5);
        RecArr[2]."Code" := 'LN';
        TempArr[2].Reset();
        TempArr[2].DeleteAll();
        if Rows then
            Fmt.FillEntry(TempArr[2], 2);
        Fmt.DirtyEntry(TempArr[2]);
        I22[2, 2] := 8;
        CuArr[2].SetN(6);
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' dec=' + Format(Dec[2], 0, 9) + ' cod=' + Cod[2] + ' bol=' + Format(Bol[2]) + ' txt=' + Txt[2] + ' rec=' + RecArr[2].GetFilters() + '/' + RecArr[2]."Code" + ' tarr=[' + Fmt.EntryState(TempArr[2]) + '] i22=' + Format(I22[2, 2]) + ' cu=' + Format(CuArr[2].GetN()));
    end;
}

codeunit 62620 "CTW GR Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        RR: array[3] of RecordRef;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
        I: Integer;
        FR: FieldRef;
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Clear(RR);
        RR[1].Open(Database::"CTO Entry", true);
        for I := 1 to 2 do begin
            RR[1].Init();
            RR[1].Field(1).Value := I;
            RR[1].Insert();
        end;
        RR[2].Open(Database::"CTW Setup");
        FR := RR[2].Field(1);
        FR.SetRange('K');
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' rr=' + Ref(RR[1]) + ';' + Ref(RR[2]) + ';' + Ref(RR[3]));
    end;

    local procedure Ref(var R: RecordRef): Text
    begin
        if R.Number() = 0 then
            exit('closed');
        exit(Format(R.Number()) + ':' + Format(R.Count()) + ':' + R.GetFilters());
    end;
}

codeunit 62621 "CTW H Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        Dlg: Dialog;
        RId: RecordId;
        DF: DateFormula;
        EI: ErrorInfo;
        JT: JsonToken;
        Nt: Notification;
        V: Variant;
        OutS: OutStream;
        Blb: Record "CTW Blob" temporary;
        Pg: Page "CTW Page";
        Rp: Report "CTW Report";
        Qr: Query "CTW Query";
        RRS: RecordRef;
        TB: TextBuilder;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
        Setup: Record "CTW Setup";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Setup.K := 'RID';
        RId := Setup.RecordId();
        Evaluate(DF, '<1D>');
        EI.Message('boom');
        JT.ReadFrom('{"a":1}');
        Nt.Message('note');
        V := 42;
        Blb.DeleteAll();
        Blb.Insert();
        Blb.Content.CreateOutStream(OutS);
        Qr.SetRange(K, 'K');
        Clear(RRS);
        RRS.Open(Database::"CTW Setup");
        TB.Clear();
        TB.Append('tb');
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' rid=' + Format(RId) + ' df=' + Format(DF) + ' ei=' + EI.Message() + ' jt=' + Json() + ' nt=' + Nt.Message() + ' v=' + Format(V) + ' out=' + Wr() + ' blob=' + Format(Blb.Count()) + ' qr=' + Qr.GetFilter(K) + ' rrs=' + Format(RRS.Number()) + ' tb=' + TB.ToText());
    end;

    local procedure Json(): Text
    var
        T: Text;
    begin
        if not TryJson(T) then
            exit('err');
        exit(T);
    end;

    [TryFunction]
    local procedure TryJson(var T: Text)
    begin
        JT.WriteTo(T);
    end;

    local procedure Wr(): Text
    begin
        if TryWr() then
            exit('ok');
        exit('err');
    end;

    [TryFunction]
    local procedure TryWr()
    begin
        OutS.WriteText('w');
    end;
}

codeunit 62623 "CTW IN Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        Tn: Codeunit "CTW TN Sub";
        Num: Integer;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Tn.Fill();
        Num := 5;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' tn=' + Tn.State() + ' num=' + Format(Num));
    end;
}

codeunit 62624 "CTW JC Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        Cyc: Codeunit "CTW Cyc";
        Num: Integer;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Cyc.Fill();
        Num := 5;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' cyc=' + Cyc.State() + ' num=' + Format(Num));
    end;
}

codeunit 62625 "CTW JD Store"
{
    var
        TempEntry: Record "CTO Entry" temporary;
        Deep: Codeunit "CTW D1";
        Num: Integer;

    procedure Prepare(Rows: Boolean)
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        TempEntry.Reset();
        TempEntry.DeleteAll();
        if Rows then
            Fmt.FillEntry(TempEntry, 3);
        Fmt.DirtyEntry(TempEntry);
        Deep.Fill();
        Num := 5;
    end;

    procedure AddAfter()
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        Fmt.AddEntry(TempEntry);
    end;

    procedure State(): Text
    var
        Fmt: Codeunit "CTO Fmt";
    begin
        exit('e[' + Fmt.EntryState(TempEntry) + ']' +
            ' deep=' + Deep.State() + ' num=' + Format(Num));
    end;
}
