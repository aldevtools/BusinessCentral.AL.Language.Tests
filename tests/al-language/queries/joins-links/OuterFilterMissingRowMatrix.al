// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-object
// Scope: in-scope
// Fixtures used: OuterFilterMissingRowObjects.al (tables 52073, 52074, 52076, 52078), OuterFilterMissingRowMatrixQueries.al
// Probe: values observed on a BC 27.5, 28.5 and 29.0 service tier with a standalone app (same results on all three).
// Facts: query filters around outer joins. BC builds all joins first, in declaration order, then filters the finished rows.
//   A link that reads a data item without a row compares the type default.
//   DataItemTableFilter: a missing data item never passes. ColumnFilter, SetRange, SetFilter: a missing root never
//   passes; a missing item that is not the root holds the type default.
//   Grouping, aggregate filter, ordering and row limit work on the rows that are left.
//   SetRange(Element) without a value removes the static ColumnFilter.
// Each result lists the rows as <parent>:<child Id>, or <parent>:<side Id or cross No>:<child Id>. 0 means no row,
// an empty parent means no parent.
// Not measured: a link on a Code field from a missing item; a link from a missing root; a CrossJoin table without rows;
// Date and Decimal root fields; an aggregate on a column of the root; run-time filters on a full join.

codeunit 52076 "LT OF Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    // Parents A, B, D, M, V (B and M hold other values in every field). Children 5 and 6 and sides 15 and 16 have no parent.
    local procedure Seed()
    var
        Parent: Record "LT OF Parent";
        Child: Record "LT OF Child";
        Side: Record "LT OF Side";
        CrossRow: Record "LT OF Cross";
    begin
        Parent.DeleteAll();
        Child.DeleteAll();
        Side.DeleteAll();
        CrossRow.DeleteAll();
        AddParent('A', false);
        AddParent('B', true);
        AddParent('D', false);
        AddParent('M', true);
        AddParent('V', false);
        AddChild(1, 'B', '', 0, 11);
        AddChild(2, 'B', 'X', 1, 0);
        AddChild(3, 'D', '', 0, 12);
        AddChild(4, 'V', 'X', 1, 14);
        AddChild(5, 'Z', '', 0, 15);
        AddChild(6, 'Z', 'X', 1, 0);
        AddSide(11, 'B', '', 1);
        AddSide(12, 'D', 'X', 0);
        AddSide(13, 'M', '', 0);
        AddSide(14, 'V', 'X', 4);
        AddSide(15, 'W', '', 6);
        AddSide(16, 'W', 'X', 5);
        CrossRow.No := 1;
        CrossRow.Insert();
    end;

    local procedure AddParent(No: Code[20]; Other: Boolean)
    var
        Parent: Record "LT OF Parent";
    begin
        Parent.Init();
        Parent.No := No;
        if Other then begin
            Parent.PC := 'X';
            Parent.PT := 'X';
            Parent.PI := 1;
            Parent.PB := true;
            Parent.PO := Parent.PO::X;
            Parent.PE := Parent.PE::X;
        end;
        Parent.Insert();
    end;

    local procedure AddChild(Id: Integer; ParentNo: Code[20]; C: Code[10]; I: Integer; SId: Integer)
    var
        Child: Record "LT OF Child";
    begin
        Child.Init();
        Child.Id := Id;
        Child.ParentNo := ParentNo;
        Child.C := C;
        Child.I := I;
        Child.SId := SId;
        Child.Insert();
    end;

    local procedure AddSide(Id: Integer; ParentNo: Code[20]; C: Code[10]; CId: Integer)
    var
        Side: Record "LT OF Side";
    begin
        Side.Id := Id;
        Side.ParentNo := ParentNo;
        Side.C := C;
        Side.CId := CId;
        Side.Insert();
    end;

    local procedure Add(var Rows: Text; P: Code[20]; Cid: Integer)
    begin
        Rows += P + ':' + Format(Cid) + ' ';
    end;

    local procedure Add3(var Rows: Text; P: Code[20]; S: Integer; Cid: Integer)
    begin
        Rows += P + ':' + Format(S) + ':' + Format(Cid) + ' ';
    end;

    local procedure ReadAll(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Result += Line;
        end;
        exit(Result);
    end;

    [Test]
    procedure Link_FromMissingItem_ComparesDefault()
    var
        Q: Query "LT OF M Link Missing";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual('A:12:0 A:13:0 B:11:1 B:0:2 D:0:3 M:12:0 M:13:0 V:14:4 ', R, 'rows');
    end;

    [Test]
    procedure TableFilter_Root_Code_Right()
    var
        Q: Query "LT OF M TF Root Code";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure TableFilter_Root_Text_Right()
    var
        Q: Query "LT OF M TF Root Text";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure TableFilter_Middle_MissingByRightJoin()
    var
        Q: Query "LT OF M TF Middle";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual('B:11:1 B:11:2 ', R, 'rows');
    end;

    [Test]
    procedure TableFilter_Child_ThenRightJoin()
    var
        Q: Query "LT OF M TF Then Right";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual('B:11:1 D:12:3 ', R, 'rows');
    end;

    [Test]
    procedure Root_ColumnElement_Code()
    var
        Q: Query "LT OF M Root Column";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Root_Filter_Text()
    var
        Q: Query "LT OF M Root Text";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Root_Filter_Integer()
    var
        Q: Query "LT OF M Root Integer";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Root_Filter_Boolean()
    var
        Q: Query "LT OF M Root Boolean";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Root_Filter_Option()
    var
        Q: Query "LT OF M Root Option";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Root_Filter_Enum()
    var
        Q: Query "LT OF M Root Enum";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Root_Filter_Text_Full()
    var
        Q: Query "LT OF M Root Text Full";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('A:0 D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Middle_Filter_MissingByRightJoin_ComparesDefault()
    var
        Q: Query "LT OF M Middle";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual(':0:5 :0:6 B:11:1 B:11:2 ', R, 'rows');
    end;

    [Test]
    procedure Root_SetRange_Blank()
    var
        Q: Query "LT OF M Root Run";
        R: Text;
    begin
        Seed(); Q.SetRange(F, ''); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Root_SetRange_TwoValues()
    var
        Q: Query "LT OF M Root Run";
        R: Text;
    begin
        Seed(); Q.SetRange(F, '', 'X'); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('B:1 B:2 D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Root_SetFilter()
    var
        Q: Query "LT OF M Root Run";
        R: Text;
    begin
        Seed(); Q.SetFilter(F, '%1|%2', '', 'X'); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('B:1 B:2 D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Child_SetRange_TwoValues()
    var
        Q: Query "LT OF M Child Run";
        R: Text;
    begin
        Seed(); Q.SetRange(F, '', 'X'); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('A:0 B:1 B:2 D:3 M:0 V:4 ', R, 'rows');
    end;

    [Test]
    procedure Then_Left()
    var
        Q: Query "LT OF M Then Left";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual('A:0:0 B:11:1 D:12:3 M:13:0 ', R, 'rows');
    end;

    [Test]
    procedure Then_Inner()
    var
        Q: Query "LT OF M Then Inner";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual('B:11:1 D:12:3 M:13:0 ', R, 'rows');
    end;

    [Test]
    procedure Then_Cross()
    var
        Q: Query "LT OF M Then Cross";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual('A:1:0 B:1:1 D:1:3 M:1:0 ', R, 'rows');
    end;

    [Test]
    procedure Then_Right()
    var
        Q: Query "LT OF M Then Right";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual(':15:0 :16:0 B:11:1 D:12:3 M:13:0 ', R, 'rows');
    end;

    [Test]
    procedure Then_Full()
    var
        Q: Query "LT OF M Then Full";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual(':15:0 :16:0 A:0:0 B:11:1 D:12:3 M:13:0 ', R, 'rows');
    end;

    [Test]
    procedure RightJoinBeforeFiltered()
    var
        Q: Query "LT OF M Right Before";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual(':15:0 :16:0 B:11:1 D:12:3 M:13:0 ', R, 'rows');
    end;

    [Test]
    procedure Then_LinkFromFiltered_Left()
    var
        Q: Query "LT OF M Link Filt Left";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual('A:12:0 A:13:0 B:11:1 D:0:3 M:12:0 M:13:0 ', R, 'rows');
    end;

    [Test]
    procedure Then_LinkFromFiltered_Inner()
    var
        Q: Query "LT OF M Link Filt Inner";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual('A:12:0 A:13:0 B:11:1 M:12:0 M:13:0 ', R, 'rows');
    end;

    [Test]
    procedure FilteredItemLinkedFromSide()
    var
        Q: Query "LT OF M Filt From Side";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add3(R, Q.P, Q.S, Q.C);
        Assert.AreEqual('B:11:1 D:12:3 M:13:0 ', R, 'rows');
    end;

    [Test]
    procedure Group_Count_MissingOnlyGroupIsZero()
    var
        Q: Query "LT OF M Group Count";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.N);
        Assert.AreEqual('A:0 B:1 D:1 M:0 ', R, 'rows');
    end;

    [Test]
    procedure Group_AggregateFilter_Zero()
    var
        Q: Query "LT OF M Group Zero";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.N);
        Assert.AreEqual('A:0 M:0 ', R, 'rows');
    end;

    [Test]
    procedure Group_Count_Right()
    var
        Q: Query "LT OF M Group Right";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.N);
        Assert.AreEqual('D:1 V:1 ', R, 'rows');
    end;

    [Test]
    procedure TopRows_Descending()
    var
        Q: Query "LT OF M Top Desc";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('M:0 D:3 ', R, 'rows');
    end;

    [Test]
    procedure TopRows_Right()
    var
        Q: Query "LT OF M Top Right";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure OrderBy_Descending()
    var
        Q: Query "LT OF M Order Desc";
        R: Text;
    begin
        Seed(); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('M:0 D:3 B:1 A:0 ', R, 'rows');
    end;

    [Test]
    procedure TopRows_RunTime_Right()
    var
        Q: Query "LT OF M Right Static";
        R: Text;
    begin
        Seed(); Q.TopNumberOfRows(1); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('D:3 ', R, 'rows');
    end;

    [Test]
    procedure SetRangeRemove_Child_Blank()
    var
        Q: Query "LT OF M Static Blank";
        R: Text;
    begin
        Seed(); Q.SetRange(F); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('A:0 B:1 B:2 D:3 M:0 V:4 ', R, 'rows');
    end;

    [Test]
    procedure SetRangeRemove_Child_X()
    var
        Q: Query "LT OF M Static X";
        R: Text;
    begin
        Seed(); Q.SetRange(F); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('A:0 B:1 B:2 D:3 M:0 V:4 ', R, 'rows');
    end;

    [Test]
    procedure SetRangeRemove_Child_ColumnElement()
    var
        Q: Query "LT OF M Static X Col";
        R: Text;
    begin
        Seed(); Q.SetRange(F); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual('A:0 B:1 B:2 D:3 M:0 V:4 ', R, 'rows');
    end;

    [Test]
    procedure SetRangeRemove_Root()
    var
        Q: Query "LT OF M Right Static";
        R: Text;
    begin
        Seed(); Q.SetRange(F); Q.Open(); while Q.Read() do Add(R, Q.P, Q.C);
        Assert.AreEqual(':5 :6 B:1 B:2 D:3 V:4 ', R, 'rows');
    end;

    [Test]
    procedure SaveAsCsv_Right()
    var
        Q: Query "LT OF M Right Static";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        Seed(); TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8); Q.SaveAsCsv(OutStr);
        Assert.AreEqual('P,CD,3V,4', ReadAll(TempBlob), 'csv');
    end;

    [Test]
    procedure SaveAsJson_Right()
    var
        Q: Query "LT OF M Right Static";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        Seed(); TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8); Q.SaveAsJson(OutStr);
        Assert.AreEqual('[{"P":"D","C":3},{"P":"V","C":4}]', ReadAll(TempBlob), 'json');
    end;
}
