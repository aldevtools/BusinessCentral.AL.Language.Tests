// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-data-type
// Scope: in-scope
// Fixtures used: SubformShownLineFixture.al (LT SL *, 80671-80691 and 80762-80767)
// Probe for al-runner issue 12617: which line a linked ListPart shows, and which row triggers fire, after a step on the host page.
// Measured: a host action that leaves the shown line in place keeps the shown line; the part reads the rows around it. A move of the
// host to another record lands the part where Find('=><') with the line key it held lands inside the new link. After the action deleted
// the shown line the part shows the line before it (after the first line: the next one).
// Trace: R/C host OnAfterGetRecord/OnAfterGetCurrRecord (+ header), r/c part (+ line), p/q Provider-linked part, s/t second subform,
//   A/E action start and end, =n shown line, sub=/two= other part's line, h= header, | end of a step. r2-3 stands for r2 r3.
// BC versions: 27+ (tested by the corpus CI matrix)

codeunit 80768 "LT SL Subform Line Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT SL Log";

    [Test]
    procedure Action_Document_Line2Of3_KeepsLine()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r2-3 r2 r1-2 r2 c2 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_Document_Line3Of3_KeepsLine()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.Last();
        Log.Reset();
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r3 r2 r1 r3 r3 c3 =3 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_Document_Line2Of25_KeepsLine()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 25, 1, 25);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r2-21 r2 r1-2 r2 c2 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_Card_KeepsLine()
    var
        Host: TestPage "LT SL Card";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r2-3 r2 r1-2 r2 c2 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_ListPlusOpenView_KeepsLine()
    var
        Host: TestPage "LT SL ListPlus";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenView();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r2-3 r2 r1-2 r2 c2 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_TrappedPageRun_KeepsLine()
    var
        Doc: Record "LT SL Doc";
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 3, 1, 3);
        Host.Trap();
        Doc.Get('D1');
        Page.Run(Page::"LT SL Document", Doc);
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r2-3 r2 r1-2 r2 c2 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_FromPageExtension_KeepsLine()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.NopX.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r2-3 r2 r1-2 r2 c2 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_PartWithAfterGetRecordOnly_KeepsLine()
    var
        Host: TestPage "LT SL Document AGR";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('r2 RD1 A E RD1 RD1 CD1 r2-3 r2 r1 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_PartWithoutRowTriggers_KeepsLine()
    var
        Host: TestPage "LT SL Document None";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_ProviderLinkedPart_KeepsLine()
    var
        Host: TestPage "LT SL Provider";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Nop.Invoke();
        Log.Add('=' + Host.Lines."Line No.".Value());
        Log.Add('sub=' + Host.Subs."Line No.".Value());
        Log.Add('h=' + Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r2-3 r2 r1-2 r2 c2 p2 p2 q2 =2 sub=2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_HiddenProviderLinkedPart_KeepsLine()
    var
        Host: TestPage "LT SL Provider Hidden";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Nop.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r2-3 r2 r1-2 r2 c2 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_TwoSubforms_EachKeepsItsLine()
    var
        Host: TestPage "LT SL Two Subforms";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines2.First();
        Host.Lines2.Next();
        Host.Lines.Last();
        Log.Reset();
        Host.Nop.Invoke();
        Log.Add('=' + Host.Lines."Line No.".Value());
        Log.Add('two=' + Host.Lines2."Line No.".Value());
        Log.Add('h=' + Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r3 r2 r1 r3 r3 c3 s2-3 s2 s1-2 s2 t2 =3 two=2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure GoToKey_RepeatingLineNos_LandsByHeldKey()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.GoToKey('D2');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 CD1 RD2 CD2 r1-3 r1 r1 c1 =1 h=D2 | RD1 CD1 r3 r2 r1 r3 r3 c3 =3 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure GoToKey_DistinctLineNos_LandsByHeldKey()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(11, 12, 21, 22);
        Host.OpenEdit();
        Host.Lines.First();
        Log.Reset();
        Host.GoToKey('D2');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 CD1 RD2 CD2 r21-22 r21 r21 c21 =21 h=D2 | RD1 CD1 r12 r11-12 r12 c12 =12 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure NextPrevious_LandsByHeldKey()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(11, 12, 21, 22);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.Next();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.Previous();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD2 CD2 r21-22 r21 r21 c21 =21 h=D2 | RD1 CD1 r12 r11-12 r12 c12 =12 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure PreviousNext_FromSecondHeader_LandsByHeldKey()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(11, 12, 21, 22);
        Host.OpenEdit();
        Host.GoToKey('D2');
        Host.Lines.First();
        Log.Reset();
        Host.Previous();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.Next();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 CD1 r12 r11-12 r12 c12 =12 h=D1 | RD2 CD2 r21-22 r21 r21 c21 =21 h=D2', Log.Get(), 'trace');
    end;

    [Test]
    procedure LastFirst_LandsByHeldKey()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Log.Reset();
        Host.Last();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.First();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD2 CD2 r1-3 r1 r1 c1 =1 h=D2 | RD1 CD1 r3 r2 r1 r3 r3 c3 =3 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure GoToKey_ProviderLinkedPart_FollowsTheLandedLine()
    var
        Host: TestPage "LT SL Provider";
    begin
        Initialize(11, 12, 21, 22);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.GoToKey('D2');
        Log.Add('=' + Host.Lines."Line No.".Value());
        Log.Add('sub=' + Host.Subs."Line No.".Value());
        Log.Add('h=' + Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D1');
        Log.Add('=' + Host.Lines."Line No.".Value());
        Log.Add('sub=' + Host.Subs."Line No.".Value());
        Log.Add('h=' + Host."No.".Value());
        Assert.AreEqual(
            'RD1 CD1 RD2 CD2 r21-22 r21 r21 c21 p21 p21 q21 =21 sub=21 h=D2 | RD1 CD1 r12 r11-12 r12 c12 p12 p12 q12 =12 sub=12 h=D1',
            Log.Get(), 'trace');
    end;

    [Test]
    procedure GoToKey_PartWithAfterGetRecordOnly_LandsByHeldKey()
    var
        Host: TestPage "LT SL Document AGR";
    begin
        Initialize(11, 12, 21, 22);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.GoToKey('D2');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 CD1 RD2 CD2 r21-22 r21 =21 h=D2 | RD1 CD1 r12 r11 =12 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure GoToKey_SameRecord_KeepsLineWithoutRead()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 3, 1, 3);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 CD1 =2 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure GoToKey_KeyWithoutHeaderField_Line3_LandsByHeldKey()
    var
        Host: TestPage "LT SL Document Entries";
    begin
        InitializeEntries();
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.GoToKey('D2');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 CD1 RD2 CD2 r4 r6 r8 r4 r2 r4 r4 c4 =4 h=D2 | RD1 CD1 r5 r7 r5 r3 r1 r5 r5 c5 =5 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure GoToKey_KeyWithoutHeaderField_Line7_LandsByHeldKey()
    var
        Host: TestPage "LT SL Document Entries";
    begin
        InitializeEntries();
        Host.OpenEdit();
        Host.Lines.Last();
        Log.Reset();
        Host.GoToKey('D2');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 CD1 RD2 CD2 r8 r6 r4 r2 r8 r8 c8 =8 h=D2 | RD1 CD1 r7 r5 r3 r1 r7 r7 c7 =7 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure GoToKey_HeaderWithoutLines_ReturnsToLastLine()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 3, 1, 0);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.GoToKey('D2');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 CD1 RD2 CD2 c0 c0 c0 =0 h=D2 | RD1 CD1 r3 r2 r1 r3 r3 c3 =3 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure GoToKey_HeaderWithoutLines_ProviderLinkedPart()
    var
        Host: TestPage "LT SL Provider";
    begin
        Initialize(1, 3, 1, 0);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Log.Reset();
        Host.GoToKey('D2');
        Log.Add('=' + Host.Lines."Line No.".Value());
        Log.Add('sub=' + Host.Subs."Line No.".Value());
        Log.Add('h=' + Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D1');
        Log.Add('=' + Host.Lines."Line No.".Value());
        Log.Add('sub=' + Host.Subs."Line No.".Value());
        Log.Add('h=' + Host."No.".Value());
        Assert.AreEqual(
            'RD1 CD1 RD2 CD2 c0 c0 c0 q0 q0 q0 =0 sub=0 h=D2 | RD1 CD1 r3 r2 r1 r3 r3 c3 p3 p3 q3 =3 sub=3 h=D1',
            Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_ModifiesShownLine_KeepsLine()
    var
        Host: TestPage "LT SL Document";
    begin
        OpenOnTens(Host, 2);
        Log.SetTarget(20);
        Host.ModLine.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r20 r30 r20 r10 r20 r20 c20 =20 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_InsertsLineBefore_KeepsLine()
    var
        Host: TestPage "LT SL Document";
    begin
        OpenOnTens(Host, 2);
        Log.SetTarget(20);
        Host.InsBefore.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r20 r30 r20 r15 r10 r20 r20 c20 =20 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_CurrPageUpdateFalse_KeepsLine()
    var
        Host: TestPage "LT SL Document";
    begin
        OpenOnTens(Host, 2);
        Host.UpdF.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r20 r30 r20 r10 r20 r20 c20 =20 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_SaveRecord_KeepsLine_OneHostRead()
    var
        Host: TestPage "LT SL Document";
    begin
        OpenOnTens(Host, 2);
        Host.Save.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 r20 r30 r20 r10 r20 r20 c20 =20 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_DeletesShownLine2Of3_ShowsLineBefore()
    var
        Host: TestPage "LT SL Document";
    begin
        OpenOnTens(Host, 2);
        Log.SetTarget(20);
        Host.DelLine.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 =10 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_DeletesShownFirstLine_ShowsNextLine()
    var
        Host: TestPage "LT SL Document";
    begin
        OpenOnTens(Host, 1);
        Log.SetTarget(10);
        Host.DelLine.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 r20 r20 c20 RD1 CD1 r20 r30 r20 r20 c20 =20 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_DeletesShownLine3Of5_ShowsLineBefore()
    var
        Host: TestPage "LT SL Document";
        LineNo: Integer;
    begin
        Initialize(1, 0, 1, 0);
        for LineNo := 1 to 5 do
            AddLine('D1', LineNo * 10);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Next();
        Host.Lines.Next();
        Log.Reset();
        Log.SetTarget(30);
        Host.DelLine.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 r20 r20 c20 RD1 CD1 r20 r40 r50 r20 r10 r20 r20 c20 =20 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_DeletesOnlyLine_ShowsBlankLine()
    var
        Host: TestPage "LT SL Document";
    begin
        Initialize(1, 0, 1, 0);
        AddLine('D1', 10);
        Host.OpenEdit();
        Host.Lines.First();
        Log.Reset();
        Log.SetTarget(10);
        Host.DelLine.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 c0 RD1 CD1 c0 c0 c0 =0 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_DeletesOtherLine_KeepsLine()
    var
        Host: TestPage "LT SL Document";
    begin
        OpenOnTens(Host, 2);
        Log.SetTarget(10);
        Host.DelLine.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual('RD1 A E RD1 RD1 CD1 r20 r30 r20 r20 c20 =20 h=D1', Log.Get(), 'trace');
    end;

    [Test]
    procedure Action_DeletesShownLine_ThenGoToKey_UsesTheNewLine()
    var
        Host: TestPage "LT SL Document";
    begin
        OpenOnTens(Host, 2);
        Log.SetTarget(20);
        Host.DelLine.Invoke();
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D2');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Log.Add('|');
        Host.GoToKey('D1');
        Shown(Host.Lines."Line No.".Value(), Host."No.".Value());
        Assert.AreEqual(
            'RD1 A E RD1 r10 r10 c10 RD1 CD1 r10 r30 r10 r10 c10 =10 h=D1 | RD1 CD1 RD2 CD2 r10 r20 r30 r10 r10 c10 =10 h=D2 | RD1 CD1 r30 r10 r30 r30 c30 =30 h=D1',
            Log.Get(), 'trace');
    end;

    // Header D1 with lines FirstD1..LastD1, header D2 with FirstD2..LastD2, one sub row per line. A Last of 0 means no line.
    local procedure Initialize(FirstD1: Integer; LastD1: Integer; FirstD2: Integer; LastD2: Integer)
    var
        Doc: Record "LT SL Doc";
        Line: Record "LT SL Line";
        SubRow: Record "LT SL Sub";
        LineNo: Integer;
    begin
        Doc.DeleteAll();
        Line.DeleteAll();
        SubRow.DeleteAll();
        Doc."No." := 'D1';
        Doc.Insert();
        Doc."No." := 'D2';
        Doc.Insert();
        for LineNo := FirstD1 to LastD1 do
            AddLine('D1', LineNo);
        for LineNo := FirstD2 to LastD2 do
            AddLine('D2', LineNo);
        Log.Reset();
    end;

    local procedure AddLine(DocNo: Code[10]; LineNo: Integer)
    var
        Line: Record "LT SL Line";
        SubRow: Record "LT SL Sub";
    begin
        Line."Doc No." := DocNo;
        Line."Line No." := LineNo;
        Line.Insert();
        SubRow."Doc No." := DocNo;
        SubRow."Line No." := LineNo;
        SubRow."Sub No." := 1;
        SubRow.Insert();
    end;

    // D1 holds entries 1,3,5,7 and D2 holds 2,4,6,8.
    local procedure InitializeEntries()
    var
        Entry: Record "LT SL Entry";
        LineNo: Integer;
    begin
        Initialize(1, 0, 1, 0);
        Entry.DeleteAll();
        for LineNo := 1 to 8 do begin
            if LineNo mod 2 = 1 then
                Entry."Doc No." := 'D1'
            else
                Entry."Doc No." := 'D2';
            Entry."Line No." := LineNo;
            Entry.Insert();
        end;
    end;

    // Both headers hold lines 10, 20 and 30; the part of D1 stands on line number Position.
    local procedure OpenOnTens(var Host: TestPage "LT SL Document"; Position: Integer)
    var
        Index: Integer;
    begin
        Initialize(1, 0, 1, 0);
        for Index := 1 to 3 do begin
            AddLine('D1', Index * 10);
            AddLine('D2', Index * 10);
        end;
        Host.OpenEdit();
        Host.Lines.First();
        for Index := 2 to Position do
            Host.Lines.Next();
        Log.Reset();
    end;

    local procedure Shown(LineNo: Text; HeaderNo: Text)
    begin
        Log.Add('=' + LineNo);
        Log.Add('h=' + HeaderNo);
    end;
}
