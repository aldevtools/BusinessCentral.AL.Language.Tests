// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained tables, log, part pages, host pages and page extensions 65230..65257, 65258, 65259 and 65277
// A Provider part that loaded no row: rows stored behind it, writes on the linked part, stored blank values, host page types.
// Also a read-only CardPart Provider by host page type, on hosts opened by the test, by Page.Run and by Page.RunModal.
// BC versions: 27, 28, 29
codeunit 65257 "OBJ PLR Provider Tests"
{
    Subtype = Test;

    [Test]
    procedure RowStoredBehind_FactBoxes_First()
    // CLAIM: a Provider part that loaded no row answers No to First and GoToKey and reads nothing after a line was stored behind it, until the host moves (both parts in FactBoxes, First).
    var
        P: TestPage "OBJ PLR CardFBRORO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset(); S := 'a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        InsLine(); S += ' ins:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Lines.First(); S += ' mv=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Detail.First(); S += ' dfirst=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('L_FB_RO_BehindFirst', S);
        Observer.Expect('L_FB_RO_BehindFirst', 'a: line= det= ref= log= ins: line= det= ref= log= mv=No line= det= ref= log= dfirst=No line= det= ref= log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line=20 det=twenty ref=20 log=host-row(H1) | host-row(H2) | lr(20) | dr(twenty;20;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure RowStoredBehind_FactBoxes_GoToKey()
    // CLAIM: a Provider part that loaded no row answers No to First and GoToKey and reads nothing after a line was stored behind it, until the host moves (both parts in FactBoxes, GoToKey).
    var
        P: TestPage "OBJ PLR CardFBRORO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset(); S := 'a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        InsLine(); S += ' ins:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Lines.GoToKey('H2', 20); S += ' mv=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Detail.First(); S += ' dfirst=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('L_FB_RO_BehindGoTo', S);
        Observer.Expect('L_FB_RO_BehindGoTo', 'a: line= det= ref= log= ins: line= det= ref= log= mv=No line= det= ref= log= dfirst=No line= det= ref= log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line=20 det=twenty ref=20 log=host-row(H1) | host-row(H2) | lr(20) | dr(twenty;20;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure RowStoredBehind_ExtensionPart_First()
    // CLAIM: a Provider part that loaded no row answers No to First and GoToKey and reads nothing after a line was stored behind it, until the host moves (the linked part added to Content by a page extension).
    var
        P: TestPage "OBJ PLR CardXCRORO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset(); S := 'a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        InsLine(); S += ' ins:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Lines.First(); S += ' mv=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Detail.First(); S += ' dfirst=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('L_XC_RO_BehindFirst', S);
        Observer.Expect('L_XC_RO_BehindFirst', 'a: line= det= ref= log= ins: line= det= ref= log= mv=No line= det= ref= log= dfirst=No line= det= ref= log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line=20 det=twenty ref=20 log=host-row(H1) | host-row(H2) | lr(20) | dr(twenty;20;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure RowStoredBehind_EditableContent_First()
    // CLAIM: an editable Provider part without a line stands on its new line; after a line was stored behind it, First on it answers No until the host moves, and the linked part shows the stored row with the blank link value (both parts in Content).
    var
        P: TestPage "OBJ PLR CardCTRWRO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset(); S := 'a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        InsLine(); S += ' ins:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Lines.First(); S += ' mv=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Detail.First(); S += ' dfirst=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('L_CT_RW_BehindFirst', S);
        Observer.Expect('L_CT_RW_BehindFirst', 'a: line=0 det=zero ref=0 log= ins: line=0 det=zero ref=0 log= mv=No line=0 det=zero ref=0 log= dfirst=Yes line=0 det=zero ref=0 log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line=20 det=twenty ref=20 log=host-row(H1) | host-row(H2) | lr(20) | dr(twenty;20;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure RowStoredBehind_BothExtensionFactBoxes_First()
    // CLAIM: a Provider part that loaded no row answers No to First and GoToKey and reads nothing after a line was stored behind it, until the host moves (both parts added to FactBoxes by a page extension).
    var
        P: TestPage "OBJ PLR CardBFRORO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset(); S := 'a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        InsLine(); S += ' ins:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Lines.First(); S += ' mv=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        F := P.Detail.First(); S += ' dfirst=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('L_BF_RO_BehindFirst', S);
        Observer.Expect('L_BF_RO_BehindFirst', 'a: line= det= ref= log= ins: line= det= ref= log= mv=No line= det= ref= log= dfirst=No line= det= ref= log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line=20 det=twenty ref=20 log=host-row(H1) | host-row(H2) | lr(20) | dr(twenty;20;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure BlankRowStoredLater_FactBoxes()
    // CLAIM: a detail row stored under the blank link value after the host moved is not shown by the linked part (both parts in FactBoxes).
    var
        P: TestPage "OBJ PLR CardFBRORO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(false, false, false); P.OpenEdit(); Lg.Reset(); P.GoToKey('H2'); S := 'move=' + Lg.Dump(); InsZero();
        S += ' a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); F := P.Detail.First(); S += ' first=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('Z_FB_RO_RO_later', S);
        Observer.Expect('Z_FB_RO_RO_later', 'move=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  a: line= det= ref= log= first=No line= det= ref= log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line= det= ref= log=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure BlankRowStoredLater_ExtensionPart()
    // CLAIM: a detail row stored under the blank link value after the host moved is not shown by a linked part a page extension added to Content.
    var
        P: TestPage "OBJ PLR CardXCRORO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(false, false, false); P.OpenEdit(); Lg.Reset(); P.GoToKey('H2'); S := 'move=' + Lg.Dump(); InsZero();
        S += ' a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); F := P.Detail.First(); S += ' first=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('Z_XC_RO_RO_later', S);
        Observer.Expect('Z_XC_RO_RO_later', 'move=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  a: line= det= ref= log= first=No line= det= ref= log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line= det= ref= log=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure EditableLinkedPart_FactBoxes_NoBlankRow()
    // CLAIM: an editable linked part over a read-only Provider without a line: its triggers and values (both parts in FactBoxes).
    var
        P: TestPage "OBJ PLR CardFBRORW";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(false, false, false); P.OpenEdit(); Lg.Reset(); P.GoToKey('H2'); S := 'move=' + Lg.Dump();
        S += ' a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); F := P.Detail.First(); S += ' first=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('Z_FB_RO_RW_none', S);
        Observer.Expect('Z_FB_RO_RW_none', 'move=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  a: line= det= ref= log= first=No line= det= ref= log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line= det= ref= log=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure EditableLinkedPart_ExtensionPart_NoBlankRow()
    // CLAIM: an editable linked part a page extension added to Content over a read-only Provider without a line: its triggers and values.
    var
        P: TestPage "OBJ PLR CardXCRORW";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(false, false, false); P.OpenEdit(); Lg.Reset(); P.GoToKey('H2'); S := 'move=' + Lg.Dump();
        S += ' a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); F := P.Detail.First(); S += ' first=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('Z_XC_RO_RW_none', S);
        Observer.Expect('Z_XC_RO_RW_none', 'move=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) | dnew(0;) | dr(;0;) | dnew(0;) | dr(;0;) |  a: line= det= ref=0 log= first=No line= det= ref=0 log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line= det= ref=0 log=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) | dnew(0;) | dr(;0;) | dnew(0;) | dr(;0;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure EditableProvider_ExtensionPart_NoBlankRow()
    // CLAIM: a read-only linked part a page extension added to Content over an editable Provider without a line: its triggers and values.
    var
        P: TestPage "OBJ PLR CardXCRWRO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        F: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(false, false, false); P.OpenEdit(); Lg.Reset(); P.GoToKey('H2'); S := 'move=' + Lg.Dump();
        S += ' a:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); F := P.Detail.First(); S += ' first=' + Format(F) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        P.GoToKey('H1'); S += ' h1:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump(); P.GoToKey('H2'); S += ' h2:' + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('Z_XC_RW_RO_none', S);
        Observer.Expect('Z_XC_RW_RO_none', 'move=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | lnew(0) | lr(0) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  a: line=0 det= ref= log= first=No line=0 det= ref= log= h1: line=10 det=ten ref=10 log=host-row(H1) | lr(10) | dr(ten;10;) |  h2: line=0 det= ref= log=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | lnew(0) | lr(0) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) | ');
        Observer.Verify();
    end;

    [Test]
    procedure ExtensionPart_SetValue_ChangesBlankLinkRow()
    // CLAIM: SetValue on a linked part a page extension added to Content, over a Provider without a line, changes the stored row that has the blank link value and adds no row; rows of the line and detail tables are part of the result.
    var
        P: TestPage "OBJ PLR CardXCRWRW";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset();
        P.Detail.Info.SetValue('typed'); S := 'set=' + Lg.Dump() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' line=' + P.Lines.LineNo.Value();
        P.Close(); S += ' closed=' + Lg.Dump() + St();
        Observer.Observe('W_XC_RW_Set', S);
        Observer.Expect('W_XC_RW_Set', 'set= det=typed ref=0 line=0 closed= L=1:H1/10/C10, D=4:1/10/ten,2/0/typed,3/7/seven,4/20/twenty,');
        Observer.Verify();
    end;

    [Test]
    procedure BothExtensionContent_NewSetValue_StoresBlankLink()
    // CLAIM: New then SetValue with both parts added to Content by a page extension stores a row with the blank link value; rows of the line and detail tables are part of the result.
    var
        P: TestPage "OBJ PLR CardBXRWRW";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset();
        P.Detail.New(); P.Detail.Info.SetValue('typed'); S := 'set=' + Lg.Dump() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' line=' + P.Lines.LineNo.Value();
        P.Close(); S += ' closed=' + Lg.Dump() + St();
        Observer.Observe('W_BX_RW_NewSet', S);
        Observer.Expect('W_BX_RW_NewSet', 'set=dnew(0;) | dr(;0;) |  det=typed ref=0 line=0 closed=d-ins(0) |  L=1:H1/10/C10, D=5:0/0/typed,1/10/ten,2/0/zero,3/7/seven,4/20/twenty,');
        Observer.Verify();
    end;

    [Test]
    procedure ReadOnlyProvider_Content_SetValue_StoresBlankLink()
    // CLAIM: SetValue on an editable linked part over a read-only Provider in Content; rows of the line and detail tables are part of the result.
    var
        P: TestPage "OBJ PLR CardCTRORW";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset();
        P.Detail.Info.SetValue('typed'); S := 'set=' + Lg.Dump() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' line=' + P.Lines.LineNo.Value();
        P.Close(); S += ' closed=' + Lg.Dump() + St();
        Observer.Observe('W_CT_RO_Set', S);
        Observer.Expect('W_CT_RO_Set', 'set= det=typed ref=0 line= closed=d-ins(0) |  L=1:H1/10/C10, D=5:0/0/typed,1/10/ten,2/0/zero,3/7/seven,4/20/twenty,');
        Observer.Verify();
    end;

    [Test]
    procedure EditableProvider_FactBoxes_SetValue_Errors()
    // CLAIM: SetValue on a linked part over an editable Provider without a line raises the missing row error (both parts in FactBoxes).
    var
        P: TestPage "OBJ PLR CardFBRWRW";
        Lg: Codeunit "OBJ PLR Log";
        Assert: Codeunit Assert;
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset();
        asserterror P.Detail.Info.SetValue('typed');
        Assert.ExpectedError('The row does not exist on the TestPage.');
    end;

    [Test]
    procedure BothExtensionFactBoxes_SetValue_Errors()
    // CLAIM: SetValue on a linked part over a Provider without a line raises the missing row error (both parts added to FactBoxes by a page extension).
    var
        P: TestPage "OBJ PLR CardBFRWRW";
        Lg: Codeunit "OBJ PLR Log";
        Assert: Codeunit Assert;
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset();
        asserterror P.Detail.Info.SetValue('typed');
        Assert.ExpectedError('The row does not exist on the TestPage.');
    end;

    [Test]
    procedure NewCard_FactBoxRead_StoredBlankKeyLine()
    // CLAIM: reading a single FactBox part after OpenNew while a line with a blank host key is stored: whether the host is inserted by the call, after the key is typed and at Close.
    var
        P: TestPage "OBJ PLR CardOneRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, true, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + P.Lines.LineNo.Value(); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardOneRO_Lines_Read_BL', S);
        Observer.Expect('N_CardOneRO_Lines_Read_BL', 'open=host-row() | lr(5) |  v=5 call= blank=No typed=lr(5) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBoxPartVisible_StoredBlankKeyLine()
    // CLAIM: Visible on a single FactBox part after OpenNew while a line with a blank host key is stored: whether the host is inserted.
    var
        P: TestPage "OBJ PLR CardOneRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, true, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + Format(P.Lines.Visible()); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardOneRO_Lines_PVis_BL', S);
        Observer.Expect('N_CardOneRO_Lines_PVis_BL', 'open=host-row() | lr(5) |  v=Yes call= blank=No typed=lr(5) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBoxCardPartRead_StoredBlankKeyLine()
    // CLAIM: reading a single FactBox CardPart after OpenNew while a line with a blank host key is stored: whether the host is inserted.
    var
        P: TestPage "OBJ PLR CardOneCPRO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, true, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + P.Lines.LineNo.Value(); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardOneCP_Lines_Read_BL', S);
        Observer.Expect('N_CardOneCP_Lines_Read_BL', 'open=host-row() | lr(5) |  v=5 call= blank=No typed=lr(5) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentHost_GoToKey_NoLine()
    // CLAIM: a Document host moving to a header without lines: the trigger trace and values of a Provider chain in FactBoxes.
    var
        P: TestPage "OBJ PLR DocFBRORO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); Lg.Reset(); P.GoToKey('H2'); S := 'move=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('R_DocFB_EditGoTo', S);
        Observer.Expect('R_DocFB_EditGoTo', 'move=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusHost_Open_ExtensionPart_NoLine()
    // CLAIM: a ListPlus host opening on a header without lines, the linked part added to Content by a page extension.
    var
        P: TestPage "OBJ PLR LPXCRORO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, true); P.OpenEdit(); S := 'open=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('R_LPXC_EditLand', S);
        Observer.Expect('R_LPXC_EditLand', 'open=host-row(H0) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH_DocXC')]
    procedure DocumentHost_PageRun_ExtensionPart_NoLine()
    // CLAIM: Page.Run of a Document handed to a PageHandler on a header without lines, the linked part added to Content by a page extension.
    var
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); H.Get('H2'); Page.Run(Page::"OBJ PLR DocXCRORO", H); S := Lg.Obs();
        Observer.Observe('R_DocXC_Run', S);
        Observer.Expect('R_DocXC_Run', 'open=host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MH_CardFB')]
    procedure CardHost_RunModal_FactBoxes_NoLine()
    // CLAIM: Page.RunModal of a Card handed to a ModalPageHandler on a header without lines (both parts in FactBoxes).
    var
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); H.Get('H2'); Page.RunModal(Page::"OBJ PLR CardFBRORO", H); S := Lg.Obs();
        Observer.Observe('R_CardFB_Modal', S);
        Observer.Expect('R_CardFB_Modal', 'open=host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBox_PartVisible()
    // CLAIM: Visible on a single FactBox part after OpenNew: whether the host is inserted by the call, after the key is typed and at Close.
    var
        P: TestPage "OBJ PLR CardOneRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + Format(P.Lines.Visible()); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardOneRO_Lines_PVis', S);
        Observer.Expect('N_CardOneRO_Lines_PVis', 'open=host-row() | lnew(0) | lr(0) |  v=Yes call= blank=No typed=lnew(0) | lr(0) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBox_PartEditable()
    // CLAIM: Editable on a single FactBox part after OpenNew: whether the host is inserted by the call, after the key is typed and at Close.
    var
        P: TestPage "OBJ PLR CardOneRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + Format(P.Lines.Editable()); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardOneRO_Lines_PEd', S);
        Observer.Expect('N_CardOneRO_Lines_PEd', 'open=host-row() | lnew(0) | lr(0) |  v=No call= blank=No typed=lnew(0) | lr(0) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBox_FieldVisible()
    // CLAIM: Visible of a field of a single FactBox part after OpenNew: whether the host is inserted by the call, after the key is typed and at Close.
    var
        P: TestPage "OBJ PLR CardOneRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + Format(P.Lines.LineNo.Visible()); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardOneRO_Lines_CVis', S);
        Observer.Expect('N_CardOneRO_Lines_CVis', 'open=host-row() | lnew(0) | lr(0) |  v=Yes call= blank=No typed=lnew(0) | lr(0) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBox_FieldEditable()
    // CLAIM: Editable of a field of a single FactBox part after OpenNew: whether the host is inserted by the call, after the key is typed and at Close.
    var
        P: TestPage "OBJ PLR CardOneRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + Format(P.Lines.LineNo.Editable()); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardOneRO_Lines_CEd', S);
        Observer.Expect('N_CardOneRO_Lines_CEd', 'open=host-row() | lnew(0) | lr(0) |  v=No call= blank=No typed=lnew(0) | lr(0) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBoxLinkedToContentProvider_PartVisible()
    // CLAIM: Visible on a FactBoxes part linked through a Content Provider after OpenNew: whether the host is inserted by the call, after the key is typed and at Close.
    var
        P: TestPage "OBJ PLR CardCFRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + Format(P.Detail.Visible()); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardCFRO_Detail_PVis', S);
        Observer.Expect('N_CardCFRO_Detail_PVis', 'open=host-row() | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  v=Yes call= blank=No typed=lnew(0) | lr(0) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBoxLinkedToContentProvider_PartEditable()
    // CLAIM: Editable on a FactBoxes part linked through a Content Provider after OpenNew: whether the host is inserted by the call, after the key is typed and at Close.
    var
        P: TestPage "OBJ PLR CardCFRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + Format(P.Detail.Editable()); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardCFRO_Detail_PEd', S);
        Observer.Expect('N_CardCFRO_Detail_PEd', 'open=host-row() | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  v=No call= blank=No typed=lnew(0) | lr(0) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBoxLinkedToContentProvider_FieldVisible()
    // CLAIM: Visible of a field of a FactBoxes part linked through a Content Provider after OpenNew: whether the host is inserted by the call, after the key is typed and at Close.
    var
        P: TestPage "OBJ PLR CardCFRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + Format(P.Detail.Info.Visible()); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardCFRO_Detail_CVis', S);
        Observer.Expect('N_CardCFRO_Detail_CVis', 'open=host-row() | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  v=Yes call= blank=No typed=lnew(0) | lr(0) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure NewCard_FactBoxLinkedToContentProvider_FieldEditable()
    // CLAIM: Editable of a field of a FactBoxes part linked through a Content Provider after OpenNew: whether the host is inserted by the call, after the key is typed and at Close.
    var
        P: TestPage "OBJ PLR CardCFRORO";
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenNew(); S := 'open=' + Lg.Dump();
        S += ' v=' + Format(P.Detail.Info.Editable()); S += ' call=' + Lg.Dump() + ' blank=' + Format(H.Get(''));
        P."No.".SetValue('H3'); S += ' typed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3'));
        P.Close(); S += ' closed=' + Lg.Dump() + ' stored=' + Format(H.Get('H3')) + ' blank=' + Format(H.Get(''));
        Observer.Observe('N_CardCFRO_Detail_CEd', S);
        Observer.Expect('N_CardCFRO_Detail_CEd', 'open=host-row() | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  v=No call= blank=No typed=lnew(0) | lr(0) |  stored=No closed=h-insrec(H3) | t-ins(H3) |  stored=Yes blank=No');
        Observer.Verify();
    end;

    [Test]
    procedure CardHost_CardPartProvider_GoToKey_NoLine()
    // CLAIM: a Card host moving to a header without lines: the trigger trace and values of a read-only CardPart Provider in FactBoxes and its linked part.
    var
        P: TestPage "OBJ PLR CardFBCPRO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); Lg.Reset(); P.GoToKey('H2'); S := 'move=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('R_CardFBCPRO_GoTo', S);
        Observer.Expect('R_CardFBCPRO_GoTo', 'move=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentHost_CardPartProvider_GoToKey_NoLine()
    // CLAIM: a Document host moving to a header without lines: the trigger trace and values of a read-only CardPart Provider in FactBoxes and its linked part.
    var
        P: TestPage "OBJ PLR DocFBCPRO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); Lg.Reset(); P.GoToKey('H2'); S := 'move=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('R_DocFBCPRO_GoTo', S);
        Observer.Expect('R_DocFBCPRO_GoTo', 'move=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusHost_CardPartProvider_GoToKey_NoLine()
    // CLAIM: a ListPlus host moving to a header without lines: the trigger trace and values of a read-only CardPart Provider in FactBoxes and its linked part.
    var
        P: TestPage "OBJ PLR LPFBCPRO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); Lg.Reset(); P.GoToKey('H2'); S := 'move=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump();
        Observer.Observe('R_LPFBCPRO_GoTo', S);
        Observer.Expect('R_LPFBCPRO_GoTo', 'move=host-row(H1) | host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH_CardFBCPRO')]
    procedure CardHost_Run_CardPartProvider_NoLine()
    // CLAIM: Page.Run of a Card page handed to a handler on a header without lines, the Provider a read-only CardPart in FactBoxes.
    var
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); H.Get('H2'); Page.Run(Page::"OBJ PLR CardFBCPRO", H); S := Lg.Obs();
        Observer.Observe('R_CardFBCPRO_Run', S);
        Observer.Expect('R_CardFBCPRO_Run', 'open=host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MH_CardFBCPRO')]
    procedure CardHost_RunModal_CardPartProvider_NoLine()
    // CLAIM: Page.RunModal of a Card page handed to a handler on a header without lines, the Provider a read-only CardPart in FactBoxes.
    var
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); H.Get('H2'); Page.RunModal(Page::"OBJ PLR CardFBCPRO", H); S := Lg.Obs();
        Observer.Observe('R_CardFBCPRO_RunModal', S);
        Observer.Expect('R_CardFBCPRO_RunModal', 'open=host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PH_DocFBCPRO')]
    procedure DocumentHost_Run_CardPartProvider_NoLine()
    // CLAIM: Page.Run of a Document page handed to a handler on a header without lines, the Provider a read-only CardPart in FactBoxes.
    var
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); H.Get('H2'); Page.Run(Page::"OBJ PLR DocFBCPRO", H); S := Lg.Obs();
        Observer.Observe('R_DocFBCPRO_Run', S);
        Observer.Expect('R_DocFBCPRO_Run', 'open=host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MH_LPFBCPRO')]
    procedure ListPlusHost_RunModal_CardPartProvider_NoLine()
    // CLAIM: Page.RunModal of a ListPlus page handed to a handler on a header without lines, the Provider a read-only CardPart in FactBoxes.
    var
        H: Record "OBJ PLR Head";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); H.Get('H2'); Page.RunModal(Page::"OBJ PLR LPFBCPRO", H); S := Lg.Obs();
        Observer.Observe('R_LPFBCPRO_RunModal', S);
        Observer.Expect('R_LPFBCPRO_RunModal', 'open=host-row(H2) | lnew(0) | lr(0) | dnew(0;) | dr(;0;) |  line= det= ref= log=');
        Observer.Verify();
    end;

    [Test]
    procedure EditableFactBoxProvider_NoLine_ReadsEmpty()
    // CLAIM: an editable repeater Provider in FactBoxes over a header without lines, opened for edit: what its numeric field and the linked part read.
    var
        P: TestPage "OBJ PLR CardFBRWRW";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(false, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset(); S := 'line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' log=' + Lg.Dump();
        Observer.Observe('R_CardFBRWRW_Empty', S);
        Observer.Expect('R_CardFBRWRW_Empty', 'line= det= log=');
        Observer.Verify();
    end;

    [Test]
    procedure ContentProviderOnNewLine_LinkedPart_GoToKey()
    // CLAIM: GoToKey on a linked repeater part whose Provider, an editable repeater in Content, passes its own new line, with a row stored under the blank value.
    var
        P: TestPage "OBJ PLR CardCTRWRO";
        Lg: Codeunit "OBJ PLR Log";
        S: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed(true, false, false); P.OpenEdit(); P.GoToKey('H2'); Lg.Reset(); S := 'mv=' + Format(P.Detail.GoToKey(2)) + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' log=' + Lg.Dump();
        Observer.Observe('R_CardCTRWRO_GoKey', S);
        Observer.Expect('R_CardCTRWRO_GoKey', 'mv=Yes line=0 det=zero log=');
        Observer.Verify();
    end;

    local procedure Seed(Zero: Boolean; BlankLine: Boolean; H0: Boolean)
    var H: Record "OBJ PLR Head"; L: Record "OBJ PLR Line"; D: Record "OBJ PLR Detail"; Lg: Codeunit "OBJ PLR Log";
    begin
     H.DeleteAll(); L.DeleteAll(); D.DeleteAll();
     if H0 then begin H."No." := 'H0'; H.Insert(); end;
     H."No." := 'H1'; H.Insert(); H."No." := 'H2'; H.Insert();
     L."Doc No." := 'H1'; L."Line No." := 10; L."Line Code" := 'C10'; L.Insert();
     if BlankLine then begin L."Doc No." := ''; L."Line No." := 5; L."Line Code" := 'C5'; L.Insert(); end;
     D."Entry No." := 1; D."Line Ref" := 10; D.Info := 'ten'; D.Insert();
     D."Entry No." := 3; D."Line Ref" := 7; D.Info := 'seven'; D.Insert();
     D."Entry No." := 4; D."Line Ref" := 20; D.Info := 'twenty'; D.Insert();
     if Zero then InsZero();
     Lg.Reset();
    end;
    local procedure InsZero() var D: Record "OBJ PLR Detail"; begin D."Entry No." := 2; D."Line Ref" := 0; D.Info := 'zero'; D.Insert(); end;
    local procedure InsLine() var L: Record "OBJ PLR Line"; begin L."Doc No." := 'H2'; L."Line No." := 20; L."Line Code" := 'C20'; L.Insert(); end;
    local procedure St(): Text var L: Record "OBJ PLR Line"; D: Record "OBJ PLR Detail"; R: Text; begin
     R := ' L=' + Format(L.Count()) + ':'; if L.FindSet() then repeat R += L."Doc No." + '/' + Format(L."Line No.") + '/' + L."Line Code" + ','; until L.Next() = 0;
     R += ' D=' + Format(D.Count()) + ':'; if D.FindSet() then repeat R += Format(D."Entry No.") + '/' + Format(D."Line Ref") + '/' + D.Info + ','; until D.Next() = 0; exit(R); end;

    [ModalPageHandler]
    procedure MH_CardFB(var P: TestPage "OBJ PLR CardFBRORO") var Lg: Codeunit "OBJ PLR Log"; begin Lg.SetObs('open=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump()); end;

    [PageHandler]
    procedure PH_DocXC(var P: TestPage "OBJ PLR DocXCRORO") var Lg: Codeunit "OBJ PLR Log"; begin Lg.SetObs('open=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump()); end;

    [PageHandler]
    procedure PH_CardFBCPRO(var P: TestPage "OBJ PLR CardFBCPRO") var Lg: Codeunit "OBJ PLR Log"; begin Lg.SetObs('open=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump()); end;

    [ModalPageHandler]
    procedure MH_CardFBCPRO(var P: TestPage "OBJ PLR CardFBCPRO") var Lg: Codeunit "OBJ PLR Log"; begin Lg.SetObs('open=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump()); end;

    [PageHandler]
    procedure PH_DocFBCPRO(var P: TestPage "OBJ PLR DocFBCPRO") var Lg: Codeunit "OBJ PLR Log"; begin Lg.SetObs('open=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump()); end;

    [ModalPageHandler]
    procedure MH_LPFBCPRO(var P: TestPage "OBJ PLR LPFBCPRO") var Lg: Codeunit "OBJ PLR Log"; begin Lg.SetObs('open=' + Lg.Dump() + ' line=' + P.Lines.LineNo.Value() + ' det=' + P.Detail.Info.Value() + ' ref=' + P.Detail.LineRef.Value() + ' log=' + Lg.Dump()); end;
}
