// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-links-joins
// Scope: in-scope
// Fixtures used: OuterFilterMissingLinkObjects.al (tables 53202 to 53205, enum 53200),
//   OuterFilterMissingLink{Type,Skip,Root}Queries.al
// Probe: values observed on a BC 28.5 service tier with a standalone app.
// Rules for a DataItemLink when an outer join left a data item without a row:
//   A link that reads a missing data item that is not the first one compares the type default. When no row holds the
//   default, the linked item is missing too. Trailing blanks of a Text value do not count.
//   A link to a data item that is present joins normally, also when it skips a missing parent. A link with two parts
//   compares the default for the missing part and the value for the present part.
//   A link that reads a missing first data item matches nothing, also when a row holds the default.
//   After all joins, a filter element sees the default in a missing item that is not the first; a missing first item
//   never passes. Sum, Min, Max and Count of a column of a missing first item give 0.
// Each row is listed as <parent No>:<child Id>:<third or leaf Id>. 0 means no row, an empty parent means no parent.
// Each cell is <state> <query>[rows]. Query names: see the query files.
// Not measured: BC 27.5 and 29.0; a filter against a Date literal; a link on a Time, DateTime, Duration or
// DateFormula field.

codeunit 53490 "LT OL Link Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    // Parents M, N, R. Child 1 belongs to M, child 2 to R, parent N has no child.
    local procedure Seed()
    var
        P: Record "LT OL Parent";
        C: Record "LT OL Child";
        T: Record "LT OL Third";
        L: Record "LT OL Leaf";
    begin
        P.DeleteAll();
        C.DeleteAll();
        T.DeleteAll();
        L.DeleteAll();
        AddParent('M', 1, DMY2Date(1, 1, 2026), 1.5);
        AddParent('N', 2, 0D, 0);
        AddParent('R', 3, DMY2Date(2, 1, 2026), 2.5);
        AddChild(1, 'M', '', 1);
        AddChild(2, 'R', 'Z', 2);
    end;

    // Third rows 11 and 12 hold the key values of children 1 and 2.
    local procedure SeedThird()
    begin
        Seed();
        AddThird(11, 1);
        AddThird(12, 2);
    end;

    local procedure SeedLeaf()
    begin
        Seed();
        AddLeaf(11, 1, 'M', 1, 'A');
        AddLeaf(12, 2, 'N', 0, '');
        AddLeaf(13, 3, 'R', 2, 'B');
        AddLeaf(14, 1, 'M', 0, '');
        AddLeaf(15, 3, 'R', 0, '');
        AddLeaf(16, 9, 'Z', 0, '');
    end;

    local procedure AddParent(No: Code[20]; KI: Integer; Dt: Date; Dc: Decimal)
    var
        P: Record "LT OL Parent";
    begin
        P.No := No;
        P.KI := KI;
        P.KC := CopyStr(No, 1, 10);
        P.Dt := Dt;
        P.Dc := Dc;
        P.Insert();
    end;

    // Kind 1 and 2 set every key field to a value of its own. Kind 0 leaves every key field at the type default.
    local procedure AddChild(Id: Integer; ParentNo: Code[20]; F: Code[10]; Kind: Integer)
    var
        C: Record "LT OL Child";
    begin
        C.Id := Id;
        C.ParentNo := ParentNo;
        C.F := F;
        if Kind = 1 then begin
            C.K1 := 1;
            C.K2 := 'A';
            C.K3 := 'a';
            C.K4 := true;
            C.K5 := C.K5::X;
            C.K6 := C.K6::X;
            C.K7 := DMY2Date(1, 1, 2026);
            C.K8 := 1.5;
            C.K9 := '{11111111-1111-1111-1111-111111111111}';
            C.K10 := 1;
        end;
        if Kind = 2 then begin
            C.K1 := 2;
            C.K2 := 'B';
            C.K3 := 'b';
            C.K4 := true;
            C.K5 := C.K5::Y;
            C.K6 := C.K6::Y;
            C.K7 := DMY2Date(2, 1, 2026);
            C.K8 := 2.5;
            C.K9 := '{22222222-2222-2222-2222-222222222222}';
            C.K10 := 2;
        end;
        C.Insert();
    end;

    // A third row with the values of child ChildId, or with the type defaults when ChildId is 0.
    local procedure AddThird(Id: Integer; ChildId: Integer)
    var
        T: Record "LT OL Third";
        C: Record "LT OL Child";
    begin
        if ChildId <> 0 then begin
            C.Get(ChildId);
            T.TransferFields(C, false);
        end;
        T.Id := Id;
        T.Insert();
    end;

    local procedure AddThirdText(Id: Integer; K3: Text[10])
    var
        T: Record "LT OL Third";
    begin
        T.Id := Id;
        T.K3 := K3;
        T.Insert();
        T.Get(Id);
        Assert.AreEqual(StrLen(K3), StrLen(T.K3), 'Setup: the trailing blank must be stored');
    end;

    local procedure AddLeaf(Id: Integer; KI: Integer; KC: Code[10]; BI: Integer; KB: Code[10])
    var
        L: Record "LT OL Leaf";
    begin
        L.Id := Id;
        L.KI := KI;
        L.KC := KC;
        L.BI := BI;
        L.KB := KB;
        L.Insert();
    end;

    local procedure Add(var R: Text; P: Code[20]; Cid: Integer; Tid: Integer)
    begin
        R += StrSubstNo('%1:%2:%3 ', P, Cid, Tid);
    end;

    local procedure Add2(var R: Text; P: Code[20]; Cid: Integer)
    begin
        R += StrSubstNo('%1:%2 ', P, Cid);
    end;

    // S0: no third row holds the default. S1: third row 10 holds the default.
    [Test]
    procedure MissingLink_Integer_ComparesDefault()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA1(R);
        AddThird(10, 0);
        R += 'S1 ';
        RunA1(R);
        Assert.AreEqual('S0 LU[M:1:11 N:0:0 R:2:12 ] IU[M:1:11 R:2:12 ] FU[M:1:11 N:0:0 R:2:12 ] LF[M:1:11 N:0:0 ] IF[M:1:11 ] FF[M:1:11 N:0:0 ] S1 LU[M:1:11 N:0:10 R:2:12 ] IU[M:1:11 N:0:10 R:2:12 ] FU[M:1:11 N:0:10 R:2:12 ] LF[M:1:11 N:0:10 ] IF[M:1:11 N:0:10 ] FF[M:1:11 N:0:10 ] ', R, 'Integer link from a missing item');
    end;

    [Test]
    procedure MissingLink_Code_ComparesDefault()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA2(R);
        AddThird(10, 0);
        R += 'S1 ';
        RunA2(R);
        Assert.AreEqual('S0 LU[M:1:11 N:0:0 R:2:12 ] IU[M:1:11 R:2:12 ] FU[M:1:11 N:0:0 R:2:12 ] LF[M:1:11 N:0:0 ] IF[M:1:11 ] FF[M:1:11 N:0:0 ] S1 LU[M:1:11 N:0:10 R:2:12 ] IU[M:1:11 N:0:10 R:2:12 ] FU[M:1:11 N:0:10 R:2:12 ] LF[M:1:11 N:0:10 ] IF[M:1:11 N:0:10 ] FF[M:1:11 N:0:10 ] ', R, 'Code link from a missing item');
    end;

    // Third row 13 holds one blank, 10 the empty text, 14 'a' with a trailing blank.
    [Test]
    procedure MissingLink_Text_ComparesDefault_TrailingBlanksIgnored()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA3(R);
        AddThirdText(13, ' ');
        R += 'S_blankonly ';
        RunA3(R);
        AddThird(10, 0);
        R += 'S_both ';
        RunA3(R);
        AddThirdText(14, 'a ');
        R += 'S_a_blank ';
        RunA3(R);
        Assert.AreEqual('S0 LU[M:1:11 N:0:0 R:2:12 ] IU[M:1:11 R:2:12 ] FU[M:1:11 N:0:0 R:2:12 ] LF[M:1:11 N:0:0 ] IF[M:1:11 ] FF[M:1:11 N:0:0 ] S_blankonly LU[M:1:11 N:0:13 R:2:12 ] IU[M:1:11 N:0:13 R:2:12 ] FU[M:1:11 N:0:13 R:2:12 ] LF[M:1:11 N:0:13 ] IF[M:1:11 N:0:13 ] FF[M:1:11 N:0:13 ] S_both LU[M:1:11 N:0:10 N:0:13 R:2:12 ] IU[M:1:11 N:0:10 N:0:13 R:2:12 ] FU[M:1:11 N:0:10 N:0:13 R:2:12 ] LF[M:1:11 N:0:10 N:0:13 ] IF[M:1:11 N:0:10 N:0:13 ] FF[M:1:11 N:0:10 N:0:13 ] S_a_blank LU[M:1:11 M:1:14 N:0:10 N:0:13 R:2:12 ] IU[M:1:11 M:1:14 N:0:10 N:0:13 R:2:12 ] FU[M:1:11 M:1:14 N:0:10 N:0:13 R:2:12 ] LF[M:1:11 M:1:14 N:0:10 N:0:13 ] IF[M:1:11 M:1:14 N:0:10 N:0:13 ] FF[M:1:11 M:1:14 N:0:10 N:0:13 ] ', R, 'Text link from a missing item');
    end;

    [Test]
    procedure MissingLink_Boolean_ComparesDefault()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA4(R);
        AddThird(10, 0);
        R += 'S1 ';
        RunA4(R);
        Assert.AreEqual('S0 LU[M:1:11 M:1:12 N:0:0 R:2:11 R:2:12 ] IU[M:1:11 M:1:12 R:2:11 R:2:12 ] FU[M:1:11 M:1:12 N:0:0 R:2:11 R:2:12 ] LF[M:1:11 M:1:12 N:0:0 ] IF[M:1:11 M:1:12 ] FF[M:1:11 M:1:12 N:0:0 ] S1 LU[M:1:11 M:1:12 N:0:10 R:2:11 R:2:12 ] IU[M:1:11 M:1:12 N:0:10 R:2:11 R:2:12 ] FU[M:1:11 M:1:12 N:0:10 R:2:11 R:2:12 ] LF[M:1:11 M:1:12 N:0:10 ] IF[M:1:11 M:1:12 N:0:10 ] FF[M:1:11 M:1:12 N:0:10 ] ', R, 'Boolean link from a missing item');
    end;

    [Test]
    procedure MissingLink_Option_ComparesDefault()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA5(R);
        AddThird(10, 0);
        R += 'S1 ';
        RunA5(R);
        Assert.AreEqual('S0 LU[M:1:11 N:0:0 R:2:12 ] IU[M:1:11 R:2:12 ] FU[M:1:11 N:0:0 R:2:12 ] LF[M:1:11 N:0:0 ] IF[M:1:11 ] FF[M:1:11 N:0:0 ] S1 LU[M:1:11 N:0:10 R:2:12 ] IU[M:1:11 N:0:10 R:2:12 ] FU[M:1:11 N:0:10 R:2:12 ] LF[M:1:11 N:0:10 ] IF[M:1:11 N:0:10 ] FF[M:1:11 N:0:10 ] ', R, 'Option link from a missing item');
    end;

    [Test]
    procedure MissingLink_Enum_ComparesDefault()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA6(R);
        AddThird(10, 0);
        R += 'S1 ';
        RunA6(R);
        Assert.AreEqual('S0 LU[M:1:11 N:0:0 R:2:12 ] IU[M:1:11 R:2:12 ] FU[M:1:11 N:0:0 R:2:12 ] LF[M:1:11 N:0:0 ] IF[M:1:11 ] FF[M:1:11 N:0:0 ] S1 LU[M:1:11 N:0:10 R:2:12 ] IU[M:1:11 N:0:10 R:2:12 ] FU[M:1:11 N:0:10 R:2:12 ] LF[M:1:11 N:0:10 ] IF[M:1:11 N:0:10 ] FF[M:1:11 N:0:10 ] ', R, 'Enum link from a missing item');
    end;

    [Test]
    procedure MissingLink_Date_ComparesDefault()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA7(R);
        AddThird(10, 0);
        R += 'S1 ';
        RunA7(R);
        Assert.AreEqual('S0 LU[M:1:11 N:0:0 R:2:12 ] IU[M:1:11 R:2:12 ] FU[M:1:11 N:0:0 R:2:12 ] LF[M:1:11 N:0:0 ] IF[M:1:11 ] FF[M:1:11 N:0:0 ] S1 LU[M:1:11 N:0:10 R:2:12 ] IU[M:1:11 N:0:10 R:2:12 ] FU[M:1:11 N:0:10 R:2:12 ] LF[M:1:11 N:0:10 ] IF[M:1:11 N:0:10 ] FF[M:1:11 N:0:10 ] ', R, 'Date link from a missing item');
    end;

    [Test]
    procedure MissingLink_Decimal_ComparesDefault()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA8(R);
        AddThird(10, 0);
        R += 'S1 ';
        RunA8(R);
        Assert.AreEqual('S0 LU[M:1:11 N:0:0 R:2:12 ] IU[M:1:11 R:2:12 ] FU[M:1:11 N:0:0 R:2:12 ] LF[M:1:11 N:0:0 ] IF[M:1:11 ] FF[M:1:11 N:0:0 ] S1 LU[M:1:11 N:0:10 R:2:12 ] IU[M:1:11 N:0:10 R:2:12 ] FU[M:1:11 N:0:10 R:2:12 ] LF[M:1:11 N:0:10 ] IF[M:1:11 N:0:10 ] FF[M:1:11 N:0:10 ] ', R, 'Decimal link from a missing item');
    end;

    [Test]
    procedure MissingLink_Guid_ComparesDefault()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA9(R);
        AddThird(10, 0);
        R += 'S1 ';
        RunA9(R);
        Assert.AreEqual('S0 LU[M:1:11 N:0:0 R:2:12 ] IU[M:1:11 R:2:12 ] FU[M:1:11 N:0:0 R:2:12 ] LF[M:1:11 N:0:0 ] IF[M:1:11 ] FF[M:1:11 N:0:0 ] S1 LU[M:1:11 N:0:10 R:2:12 ] IU[M:1:11 N:0:10 R:2:12 ] FU[M:1:11 N:0:10 R:2:12 ] LF[M:1:11 N:0:10 ] IF[M:1:11 N:0:10 ] FF[M:1:11 N:0:10 ] ', R, 'Guid link from a missing item');
    end;

    [Test]
    procedure MissingLink_BigInteger_ComparesDefault()
    var
        R: Text;
    begin
        SeedThird();
        R := 'S0 ';
        RunA10(R);
        AddThird(10, 0);
        R += 'S1 ';
        RunA10(R);
        Assert.AreEqual('S0 LU[M:1:11 N:0:0 R:2:12 ] IU[M:1:11 R:2:12 ] FU[M:1:11 N:0:0 R:2:12 ] LF[M:1:11 N:0:0 ] IF[M:1:11 ] FF[M:1:11 N:0:0 ] S1 LU[M:1:11 N:0:10 R:2:12 ] IU[M:1:11 N:0:10 R:2:12 ] FU[M:1:11 N:0:10 R:2:12 ] LF[M:1:11 N:0:10 ] IF[M:1:11 N:0:10 ] FF[M:1:11 N:0:10 ] ', R, 'BigInteger link from a missing item');
    end;

    [Test]
    procedure SkippedParent_IntegerLink_JoinsByFirstItem()
    var
        LLU: Query "LT OL BI1LLU";
        LIU: Query "LT OL BI1LIU";
        LFU: Query "LT OL BI1LFU";
        ILU: Query "LT OL BI1ILU";
        IIU: Query "LT OL BI1IIU";
        IFU: Query "LT OL BI1IFU";
        FLU: Query "LT OL BI1FLU";
        FIU: Query "LT OL BI1FIU";
        FFU: Query "LT OL BI1FFU";
        LLF: Query "LT OL BI1LLF";
        LIF: Query "LT OL BI1LIF";
        LFF: Query "LT OL BI1LFF";
        FLF: Query "LT OL BI1FLF";
        FIF: Query "LT OL BI1FIF";
        FFF: Query "LT OL BI1FFF";
        R: Text;
    begin
        SeedLeaf();
        R += 'LLU['; LLU.Open(); while LLU.Read() do Add(R, LLU.P, LLU.Cid, LLU.Tid);
        R += '] LIU['; LIU.Open(); while LIU.Read() do Add(R, LIU.P, LIU.Cid, LIU.Tid);
        R += '] LFU['; LFU.Open(); while LFU.Read() do Add(R, LFU.P, LFU.Cid, LFU.Tid);
        R += '] ILU['; ILU.Open(); while ILU.Read() do Add(R, ILU.P, ILU.Cid, ILU.Tid);
        R += '] IIU['; IIU.Open(); while IIU.Read() do Add(R, IIU.P, IIU.Cid, IIU.Tid);
        R += '] IFU['; IFU.Open(); while IFU.Read() do Add(R, IFU.P, IFU.Cid, IFU.Tid);
        R += '] FLU['; FLU.Open(); while FLU.Read() do Add(R, FLU.P, FLU.Cid, FLU.Tid);
        R += '] FIU['; FIU.Open(); while FIU.Read() do Add(R, FIU.P, FIU.Cid, FIU.Tid);
        R += '] FFU['; FFU.Open(); while FFU.Read() do Add(R, FFU.P, FFU.Cid, FFU.Tid);
        R += '] LLF['; LLF.Open(); while LLF.Read() do Add(R, LLF.P, LLF.Cid, LLF.Tid);
        R += '] LIF['; LIF.Open(); while LIF.Read() do Add(R, LIF.P, LIF.Cid, LIF.Tid);
        R += '] LFF['; LFF.Open(); while LFF.Read() do Add(R, LFF.P, LFF.Cid, LFF.Tid);
        R += '] FLF['; FLF.Open(); while FLF.Read() do Add(R, FLF.P, FLF.Cid, FLF.Tid);
        R += '] FIF['; FIF.Open(); while FIF.Read() do Add(R, FIF.P, FIF.Cid, FIF.Tid);
        R += '] FFF['; FFF.Open(); while FFF.Read() do Add(R, FFF.P, FFF.Cid, FFF.Tid);
        R += ']';
        Assert.AreEqual('LLU[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] LIU[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] LFU[:0:16 M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] ILU[M:1:11 M:1:14 R:2:13 R:2:15 ] IIU[M:1:11 M:1:14 R:2:13 R:2:15 ] IFU[:0:12 :0:16 M:1:11 M:1:14 R:2:13 R:2:15 ] FLU[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] FIU[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] FFU[:0:16 M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] LLF[M:1:11 M:1:14 N:0:12 ] LIF[M:1:11 M:1:14 N:0:12 ] LFF[:0:16 M:1:11 M:1:14 N:0:12 ] FLF[M:1:11 M:1:14 N:0:12 ] FIF[M:1:11 M:1:14 N:0:12 ] FFF[:0:16 M:1:11 M:1:14 N:0:12 ]', R, 'Integer link that skips a missing parent');
    end;

    [Test]
    procedure SkippedParent_CodeLink_JoinsByFirstItem()
    var
        LLU: Query "LT OL BC1LLU";
        LIU: Query "LT OL BC1LIU";
        LFU: Query "LT OL BC1LFU";
        ILU: Query "LT OL BC1ILU";
        IIU: Query "LT OL BC1IIU";
        IFU: Query "LT OL BC1IFU";
        FLU: Query "LT OL BC1FLU";
        FIU: Query "LT OL BC1FIU";
        FFU: Query "LT OL BC1FFU";
        LLF: Query "LT OL BC1LLF";
        LIF: Query "LT OL BC1LIF";
        LFF: Query "LT OL BC1LFF";
        FLF: Query "LT OL BC1FLF";
        FIF: Query "LT OL BC1FIF";
        FFF: Query "LT OL BC1FFF";
        R: Text;
    begin
        SeedLeaf();
        R += 'LLU['; LLU.Open(); while LLU.Read() do Add(R, LLU.P, LLU.Cid, LLU.Tid);
        R += '] LIU['; LIU.Open(); while LIU.Read() do Add(R, LIU.P, LIU.Cid, LIU.Tid);
        R += '] LFU['; LFU.Open(); while LFU.Read() do Add(R, LFU.P, LFU.Cid, LFU.Tid);
        R += '] ILU['; ILU.Open(); while ILU.Read() do Add(R, ILU.P, ILU.Cid, ILU.Tid);
        R += '] IIU['; IIU.Open(); while IIU.Read() do Add(R, IIU.P, IIU.Cid, IIU.Tid);
        R += '] IFU['; IFU.Open(); while IFU.Read() do Add(R, IFU.P, IFU.Cid, IFU.Tid);
        R += '] FLU['; FLU.Open(); while FLU.Read() do Add(R, FLU.P, FLU.Cid, FLU.Tid);
        R += '] FIU['; FIU.Open(); while FIU.Read() do Add(R, FIU.P, FIU.Cid, FIU.Tid);
        R += '] FFU['; FFU.Open(); while FFU.Read() do Add(R, FFU.P, FFU.Cid, FFU.Tid);
        R += '] LLF['; LLF.Open(); while LLF.Read() do Add(R, LLF.P, LLF.Cid, LLF.Tid);
        R += '] LIF['; LIF.Open(); while LIF.Read() do Add(R, LIF.P, LIF.Cid, LIF.Tid);
        R += '] LFF['; LFF.Open(); while LFF.Read() do Add(R, LFF.P, LFF.Cid, LFF.Tid);
        R += '] FLF['; FLF.Open(); while FLF.Read() do Add(R, FLF.P, FLF.Cid, FLF.Tid);
        R += '] FIF['; FIF.Open(); while FIF.Read() do Add(R, FIF.P, FIF.Cid, FIF.Tid);
        R += '] FFF['; FFF.Open(); while FFF.Read() do Add(R, FFF.P, FFF.Cid, FFF.Tid);
        R += ']';
        Assert.AreEqual('LLU[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] LIU[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] LFU[:0:16 M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] ILU[M:1:11 M:1:14 R:2:13 R:2:15 ] IIU[M:1:11 M:1:14 R:2:13 R:2:15 ] IFU[:0:12 :0:16 M:1:11 M:1:14 R:2:13 R:2:15 ] FLU[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] FIU[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] FFU[:0:16 M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] LLF[M:1:11 M:1:14 N:0:12 ] LIF[M:1:11 M:1:14 N:0:12 ] LFF[:0:16 M:1:11 M:1:14 N:0:12 ] FLF[M:1:11 M:1:14 N:0:12 ] FIF[M:1:11 M:1:14 N:0:12 ] FFF[:0:16 M:1:11 M:1:14 N:0:12 ]', R, 'Code link that skips a missing parent');
    end;

    [Test]
    procedure TwoPartLink_Integer_MissingPartIsDefault()
    var
        LLU: Query "LT OL BI2LLU";
        LIU: Query "LT OL BI2LIU";
        LFU: Query "LT OL BI2LFU";
        ILU: Query "LT OL BI2ILU";
        IIU: Query "LT OL BI2IIU";
        IFU: Query "LT OL BI2IFU";
        FLU: Query "LT OL BI2FLU";
        FIU: Query "LT OL BI2FIU";
        FFU: Query "LT OL BI2FFU";
        LLF: Query "LT OL BI2LLF";
        LIF: Query "LT OL BI2LIF";
        LFF: Query "LT OL BI2LFF";
        FLF: Query "LT OL BI2FLF";
        FIF: Query "LT OL BI2FIF";
        FFF: Query "LT OL BI2FFF";
        R: Text;
    begin
        SeedLeaf();
        R += 'LLU['; LLU.Open(); while LLU.Read() do Add(R, LLU.P, LLU.Cid, LLU.Tid);
        R += '] LIU['; LIU.Open(); while LIU.Read() do Add(R, LIU.P, LIU.Cid, LIU.Tid);
        R += '] LFU['; LFU.Open(); while LFU.Read() do Add(R, LFU.P, LFU.Cid, LFU.Tid);
        R += '] ILU['; ILU.Open(); while ILU.Read() do Add(R, ILU.P, ILU.Cid, ILU.Tid);
        R += '] IIU['; IIU.Open(); while IIU.Read() do Add(R, IIU.P, IIU.Cid, IIU.Tid);
        R += '] IFU['; IFU.Open(); while IFU.Read() do Add(R, IFU.P, IFU.Cid, IFU.Tid);
        R += '] FLU['; FLU.Open(); while FLU.Read() do Add(R, FLU.P, FLU.Cid, FLU.Tid);
        R += '] FIU['; FIU.Open(); while FIU.Read() do Add(R, FIU.P, FIU.Cid, FIU.Tid);
        R += '] FFU['; FFU.Open(); while FFU.Read() do Add(R, FFU.P, FFU.Cid, FFU.Tid);
        R += '] LLF['; LLF.Open(); while LLF.Read() do Add(R, LLF.P, LLF.Cid, LLF.Tid);
        R += '] LIF['; LIF.Open(); while LIF.Read() do Add(R, LIF.P, LIF.Cid, LIF.Tid);
        R += '] LFF['; LFF.Open(); while LFF.Read() do Add(R, LFF.P, LFF.Cid, LFF.Tid);
        R += '] FLF['; FLF.Open(); while FLF.Read() do Add(R, FLF.P, FLF.Cid, FLF.Tid);
        R += '] FIF['; FIF.Open(); while FIF.Read() do Add(R, FIF.P, FIF.Cid, FIF.Tid);
        R += '] FFF['; FFF.Open(); while FFF.Read() do Add(R, FFF.P, FFF.Cid, FFF.Tid);
        R += ']';
        Assert.AreEqual('LLU[M:1:11 N:0:12 R:2:13 ] LIU[M:1:11 N:0:12 R:2:13 ] LFU[:0:14 :0:15 :0:16 M:1:11 N:0:12 R:2:13 ] ILU[M:1:11 R:2:13 ] IIU[M:1:11 R:2:13 ] IFU[:0:12 :0:14 :0:15 :0:16 M:1:11 R:2:13 ] FLU[M:1:11 N:0:12 R:2:13 ] FIU[M:1:11 N:0:12 R:2:13 ] FFU[:0:14 :0:15 :0:16 M:1:11 N:0:12 R:2:13 ] LLF[M:1:11 N:0:12 ] LIF[M:1:11 N:0:12 ] LFF[:0:14 :0:15 :0:16 M:1:11 N:0:12 ] FLF[M:1:11 N:0:12 ] FIF[M:1:11 N:0:12 ] FFF[:0:14 :0:15 :0:16 M:1:11 N:0:12 ]', R, 'Two-part Integer link with one part on a missing item');
    end;

    [Test]
    procedure TwoPartLink_Code_MissingPartIsDefault()
    var
        LLU: Query "LT OL BC2LLU";
        LIU: Query "LT OL BC2LIU";
        LFU: Query "LT OL BC2LFU";
        ILU: Query "LT OL BC2ILU";
        IIU: Query "LT OL BC2IIU";
        IFU: Query "LT OL BC2IFU";
        FLU: Query "LT OL BC2FLU";
        FIU: Query "LT OL BC2FIU";
        FFU: Query "LT OL BC2FFU";
        LLF: Query "LT OL BC2LLF";
        LIF: Query "LT OL BC2LIF";
        LFF: Query "LT OL BC2LFF";
        FLF: Query "LT OL BC2FLF";
        FIF: Query "LT OL BC2FIF";
        FFF: Query "LT OL BC2FFF";
        R: Text;
    begin
        SeedLeaf();
        R += 'LLU['; LLU.Open(); while LLU.Read() do Add(R, LLU.P, LLU.Cid, LLU.Tid);
        R += '] LIU['; LIU.Open(); while LIU.Read() do Add(R, LIU.P, LIU.Cid, LIU.Tid);
        R += '] LFU['; LFU.Open(); while LFU.Read() do Add(R, LFU.P, LFU.Cid, LFU.Tid);
        R += '] ILU['; ILU.Open(); while ILU.Read() do Add(R, ILU.P, ILU.Cid, ILU.Tid);
        R += '] IIU['; IIU.Open(); while IIU.Read() do Add(R, IIU.P, IIU.Cid, IIU.Tid);
        R += '] IFU['; IFU.Open(); while IFU.Read() do Add(R, IFU.P, IFU.Cid, IFU.Tid);
        R += '] FLU['; FLU.Open(); while FLU.Read() do Add(R, FLU.P, FLU.Cid, FLU.Tid);
        R += '] FIU['; FIU.Open(); while FIU.Read() do Add(R, FIU.P, FIU.Cid, FIU.Tid);
        R += '] FFU['; FFU.Open(); while FFU.Read() do Add(R, FFU.P, FFU.Cid, FFU.Tid);
        R += '] LLF['; LLF.Open(); while LLF.Read() do Add(R, LLF.P, LLF.Cid, LLF.Tid);
        R += '] LIF['; LIF.Open(); while LIF.Read() do Add(R, LIF.P, LIF.Cid, LIF.Tid);
        R += '] LFF['; LFF.Open(); while LFF.Read() do Add(R, LFF.P, LFF.Cid, LFF.Tid);
        R += '] FLF['; FLF.Open(); while FLF.Read() do Add(R, FLF.P, FLF.Cid, FLF.Tid);
        R += '] FIF['; FIF.Open(); while FIF.Read() do Add(R, FIF.P, FIF.Cid, FIF.Tid);
        R += '] FFF['; FFF.Open(); while FFF.Read() do Add(R, FFF.P, FFF.Cid, FFF.Tid);
        R += ']';
        Assert.AreEqual('LLU[M:1:11 N:0:12 R:2:13 ] LIU[M:1:11 N:0:12 R:2:13 ] LFU[:0:14 :0:15 :0:16 M:1:11 N:0:12 R:2:13 ] ILU[M:1:11 R:2:13 ] IIU[M:1:11 R:2:13 ] IFU[:0:12 :0:14 :0:15 :0:16 M:1:11 R:2:13 ] FLU[M:1:11 N:0:12 R:2:13 ] FIU[M:1:11 N:0:12 R:2:13 ] FFU[:0:14 :0:15 :0:16 M:1:11 N:0:12 R:2:13 ] LLF[M:1:11 N:0:12 ] LIF[M:1:11 N:0:12 ] LFF[:0:14 :0:15 :0:16 M:1:11 N:0:12 ] FLF[M:1:11 N:0:12 ] FIF[M:1:11 N:0:12 ] FFF[:0:14 :0:15 :0:16 M:1:11 N:0:12 ]', R, 'Two-part Code link with one part on a missing item');
    end;

    // Child 3 has no parent. S0: no leaf holds the default key. S1: leaf 10 holds it.
    [Test]
    procedure MissingFirstItem_IntegerLink_MatchesNothing()
    var
        R: Text;
    begin
        SeedLeaf();
        AddChild(3, 'GONE', '', 0);
        R := 'S0 ';
        RunMissingRootInteger(R);
        AddLeaf(10, 0, '', 0, '');
        R += 'S1 ';
        RunMissingRootInteger(R);
        Assert.AreEqual('S0 IRL[:3:0 M:1:11 M:1:14 R:2:13 R:2:15 ] IRI[M:1:11 M:1:14 R:2:13 R:2:15 ] IFL[:3:0 M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] IFI[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] S1 IRL[:3:0 M:1:11 M:1:14 R:2:13 R:2:15 ] IRI[M:1:11 M:1:14 R:2:13 R:2:15 ] IFL[:3:0 M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] IFI[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] ', R, 'Integer link from a missing first item');
    end;

    [Test]
    procedure MissingFirstItem_CodeLink_MatchesNothing()
    var
        R: Text;
    begin
        SeedLeaf();
        AddChild(3, 'GONE', '', 0);
        R := 'S0 ';
        RunMissingRootCode(R);
        AddLeaf(10, 0, '', 0, '');
        R += 'S1 ';
        RunMissingRootCode(R);
        Assert.AreEqual('S0 CRL[:3:0 M:1:11 M:1:14 R:2:13 R:2:15 ] CRI[M:1:11 M:1:14 R:2:13 R:2:15 ] CFL[:3:0 M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] CFI[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] S1 CRL[:3:0 M:1:11 M:1:14 R:2:13 R:2:15 ] CRI[M:1:11 M:1:14 R:2:13 R:2:15 ] CFL[:3:0 M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] CFI[M:1:11 M:1:14 N:0:12 R:2:13 R:2:15 ] ', R, 'Code link from a missing first item');
    end;

    // Child 3 has no parent and holds 0 in the Decimal field.
    [Test]
    procedure MissingItem_DecimalColumnFilter_AfterJoins()
    var
        C0: Query "LT OL FDecC0";
        CN: Query "LT OL FDecCN";
        P0: Query "LT OL FDecP0";
        PN: Query "LT OL FDecPN";
        R: Text;
    begin
        Seed();
        AddChild(3, 'GONE', '', 0);
        R += 'DecC0['; C0.Open(); while C0.Read() do Add2(R, C0.P, C0.Cid);
        R += '] DecCne0['; CN.Open(); while CN.Read() do Add2(R, CN.P, CN.Cid);
        R += '] DecP0['; P0.Open(); while P0.Read() do Add2(R, P0.P, P0.Cid);
        R += '] DecPne0['; PN.Open(); while PN.Read() do Add2(R, PN.P, PN.Cid);
        R += ']';
        Assert.AreEqual('DecC0[N:0 ] DecCne0[M:1 R:2 ] DecP0[] DecPne0[M:1 R:2 ]', R, 'Decimal filter on a missing item');
    end;

    [Test]
    procedure MissingItem_DateFilter_AfterJoins()
    var
        DC: Query "LT OL FDatCN";
        DP: Query "LT OL FDatPN";
        RC: Query "LT OL FDatCR";
        RP: Query "LT OL FDatPR";
        R: Text;
    begin
        Seed();
        AddChild(3, 'GONE', '', 0);
        R += 'DateCne0D['; DC.Open(); while DC.Read() do Add2(R, DC.P, DC.Cid);
        R += '] DatePne0D['; DP.Open(); while DP.Read() do Add2(R, DP.P, DP.Cid);
        R += '] DateC_SetRange0D['; RC.SetRange(Fx, 0D); RC.Open(); while RC.Read() do Add2(R, RC.P, RC.Cid);
        R += '] DateP_SetRange0D['; RP.SetRange(Fx, 0D); RP.Open(); while RP.Read() do Add2(R, RP.P, RP.Cid);
        R += ']';
        Assert.AreEqual('DateCne0D[M:1 R:2 ] DatePne0D[M:1 R:2 ] DateC_SetRange0D[N:0 ] DateP_SetRange0D[]', R, 'Date filter on a missing item');
    end;

    // Children 3 and 4 have no parent.
    [Test]
    procedure MissingFirstItem_Aggregates_AreZero()
    var
        QR: Query "LT OL AggR";
        QF: Query "LT OL AggF";
        R: Text;
    begin
        Seed();
        AddChild(3, 'GONE', '', 0);
        AddChild(4, 'GONE2', '', 0);
        R += 'R[';
        QR.Open();
        while QR.Read() do
            R += StrSubstNo('%1:sum=%2,min=%3,max=%4,n=%5 ', QR.Cid, QR.S, QR.Mn, QR.Mx, QR.N);
        R += '] F[';
        QF.Open();
        while QF.Read() do
            R += StrSubstNo('%1:sum=%2,min=%3,max=%4,n=%5 ', QF.Cid, QF.S, QF.Mn, QF.Mx, QF.N);
        R += ']';
        Assert.AreEqual('R[1:sum=1,min=1,max=1,n=1 2:sum=3,min=3,max=3,n=1 3:sum=0,min=0,max=0,n=0 4:sum=0,min=0,max=0,n=0 ] F[0:sum=2,min=2,max=2,n=1 1:sum=1,min=1,max=1,n=1 2:sum=3,min=3,max=3,n=1 3:sum=0,min=0,max=0,n=0 4:sum=0,min=0,max=0,n=0 ]', R, 'Aggregates of a column of a missing first item');
    end;

    local procedure RunMissingRootInteger(var R: Text)
    var
        IRL: Query "LT OL MIRL";
        IRI: Query "LT OL MIRI";
        IFL: Query "LT OL MIFL";
        IFI: Query "LT OL MIFI";
    begin
        R += 'IRL['; IRL.Open(); while IRL.Read() do Add(R, IRL.P, IRL.Cid, IRL.Tid);
        R += '] IRI['; IRI.Open(); while IRI.Read() do Add(R, IRI.P, IRI.Cid, IRI.Tid);
        R += '] IFL['; IFL.Open(); while IFL.Read() do Add(R, IFL.P, IFL.Cid, IFL.Tid);
        R += '] IFI['; IFI.Open(); while IFI.Read() do Add(R, IFI.P, IFI.Cid, IFI.Tid);
        R += '] ';
    end;

    local procedure RunMissingRootCode(var R: Text)
    var
        CRL: Query "LT OL MCRL";
        CRI: Query "LT OL MCRI";
        CFL: Query "LT OL MCFL";
        CFI: Query "LT OL MCFI";
    begin
        R += 'CRL['; CRL.Open(); while CRL.Read() do Add(R, CRL.P, CRL.Cid, CRL.Tid);
        R += '] CRI['; CRI.Open(); while CRI.Read() do Add(R, CRI.P, CRI.Cid, CRI.Tid);
        R += '] CFL['; CFL.Open(); while CFL.Read() do Add(R, CFL.P, CFL.Cid, CFL.Tid);
        R += '] CFI['; CFI.Open(); while CFI.Read() do Add(R, CFI.P, CFI.Cid, CFI.Tid);
        R += '] ';
    end;

    local procedure RunA1(var R: Text)
    var
        LU: Query "LT OL A1LU"; IU: Query "LT OL A1IU"; FU: Query "LT OL A1FU";
        LF: Query "LT OL A1LF"; IF_: Query "LT OL A1IF"; FF: Query "LT OL A1FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;

    local procedure RunA2(var R: Text)
    var
        LU: Query "LT OL A2LU"; IU: Query "LT OL A2IU"; FU: Query "LT OL A2FU";
        LF: Query "LT OL A2LF"; IF_: Query "LT OL A2IF"; FF: Query "LT OL A2FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;

    local procedure RunA3(var R: Text)
    var
        LU: Query "LT OL A3LU"; IU: Query "LT OL A3IU"; FU: Query "LT OL A3FU";
        LF: Query "LT OL A3LF"; IF_: Query "LT OL A3IF"; FF: Query "LT OL A3FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;

    local procedure RunA4(var R: Text)
    var
        LU: Query "LT OL A4LU"; IU: Query "LT OL A4IU"; FU: Query "LT OL A4FU";
        LF: Query "LT OL A4LF"; IF_: Query "LT OL A4IF"; FF: Query "LT OL A4FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;

    local procedure RunA5(var R: Text)
    var
        LU: Query "LT OL A5LU"; IU: Query "LT OL A5IU"; FU: Query "LT OL A5FU";
        LF: Query "LT OL A5LF"; IF_: Query "LT OL A5IF"; FF: Query "LT OL A5FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;

    local procedure RunA6(var R: Text)
    var
        LU: Query "LT OL A6LU"; IU: Query "LT OL A6IU"; FU: Query "LT OL A6FU";
        LF: Query "LT OL A6LF"; IF_: Query "LT OL A6IF"; FF: Query "LT OL A6FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;

    local procedure RunA7(var R: Text)
    var
        LU: Query "LT OL A7LU"; IU: Query "LT OL A7IU"; FU: Query "LT OL A7FU";
        LF: Query "LT OL A7LF"; IF_: Query "LT OL A7IF"; FF: Query "LT OL A7FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;

    local procedure RunA8(var R: Text)
    var
        LU: Query "LT OL A8LU"; IU: Query "LT OL A8IU"; FU: Query "LT OL A8FU";
        LF: Query "LT OL A8LF"; IF_: Query "LT OL A8IF"; FF: Query "LT OL A8FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;

    local procedure RunA9(var R: Text)
    var
        LU: Query "LT OL A9LU"; IU: Query "LT OL A9IU"; FU: Query "LT OL A9FU";
        LF: Query "LT OL A9LF"; IF_: Query "LT OL A9IF"; FF: Query "LT OL A9FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;

    local procedure RunA10(var R: Text)
    var
        LU: Query "LT OL A10LU"; IU: Query "LT OL A10IU"; FU: Query "LT OL A10FU";
        LF: Query "LT OL A10LF"; IF_: Query "LT OL A10IF"; FF: Query "LT OL A10FF";
    begin
        R += 'LU['; LU.Open(); while LU.Read() do Add(R, LU.P, LU.Cid, LU.Tid);
        R += '] IU['; IU.Open(); while IU.Read() do Add(R, IU.P, IU.Cid, IU.Tid);
        R += '] FU['; FU.Open(); while FU.Read() do Add(R, FU.P, FU.Cid, FU.Tid);
        R += '] LF['; LF.Open(); while LF.Read() do Add(R, LF.P, LF.Cid, LF.Tid);
        R += '] IF['; IF_.Open(); while IF_.Read() do Add(R, IF_.P, IF_.Cid, IF_.Tid);
        R += '] FF['; FF.Open(); while FF.Read() do Add(R, FF.P, FF.Cid, FF.Tid);
        R += '] ';
    end;
}
