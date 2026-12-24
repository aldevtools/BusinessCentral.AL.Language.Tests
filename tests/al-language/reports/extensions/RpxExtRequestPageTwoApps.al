// Request page of a report extended by two apps (al-runner issues 10580 and 6924).
// The report and its log are in XApp A, one extension each in XApp B and XApp D (no dependency between B and D).
// Each test logs the order of the request page triggers and the Options part of the parameters.
// Objects: tests/al-language-xapp-a/RpxXaObjects.al, -xapp-b/RpxXbObjects.al, -xapp-d/RpxXdObjects.al
// Scope: in-scope (Cloud-compatible)
// BC versions: 27 to 29 (CI matrix)
// Measured on BC 28.5: every expected string is what BC raised for the same objects.

codeunit 85222 "RPX T23 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: the OnOpenPage of the base and of two extensions of other apps run, base first.
    [Test]
    [HandlerFunctions('H23')]
    procedure Report_RequestPage_TwoAppsOpenPageOnly()
    var
        Log: Codeunit "RPX XL23";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR23");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H23(var RP: TestRequestPage "RPX XR23")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85223 "RPX T24 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: OnQueryClosePage of two extensions answering true lets all three close.
    [Test]
    [HandlerFunctions('H24')]
    procedure Report_RequestPage_TwoAppsQueryClosePage()
    var
        Log: Codeunit "RPX XL24";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR24");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H24(var RP: TestRequestPage "RPX XR24")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85224 "RPX T25 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: OnOpenPage values of the extensions are saved in the request page parameters.
    [Test]
    [HandlerFunctions('H25')]
    procedure Report_RequestPage_TwoAppsOpenPageWritesVar()
    var
        Log: Codeunit "RPX XL25";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR25");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">true</Field><Field name="DValue">true</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H25(var RP: TestRequestPage "RPX XR25")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85225 "RPX T26 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: both statements of each extension OnOpenPage run before the next extension.
    [Test]
    [HandlerFunctions('H26')]
    procedure Report_RequestPage_TwoAppsOpenPageLogsTwice()
    var
        Log: Codeunit "RPX XL26";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR26");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;again;D:rp open;again;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H26(var RP: TestRequestPage "RPX XR26")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85226 "RPX T27 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: an OnOpenPage with a local variable runs in the same order.
    [Test]
    [HandlerFunctions('H27')]
    procedure Report_RequestPage_TwoAppsOpenPageWithLocal()
    var
        Log: Codeunit "RPX XL27";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR27");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H27(var RP: TestRequestPage "RPX XR27")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85227 "RPX T28 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: an OnValidate on the added fields changes no order.
    [Test]
    [HandlerFunctions('H28')]
    procedure Report_RequestPage_TwoAppsFieldWithTrigger()
    var
        Log: Codeunit "RPX XL28";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR28");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H28(var RP: TestRequestPage "RPX XR28")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85228 "RPX T29 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a Visible property on the added fields changes no order.
    [Test]
    [HandlerFunctions('H29')]
    procedure Report_RequestPage_TwoAppsFieldWithProperty()
    var
        Log: Codeunit "RPX XL29";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR29");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H29(var RP: TestRequestPage "RPX XR29")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85230 "RPX T30 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: extensions anchored after different base fields.
    [Test]
    [HandlerFunctions('H30')]
    procedure Report_RequestPage_TwoAppsDifferentAnchors()
    var
        Log: Codeunit "RPX XL30";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR30");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="OtherOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H30(var RP: TestRequestPage "RPX XR30")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85231 "RPX T31 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a log codeunit that is not SingleInstance keeps no line across the objects.
    [Test]
    [HandlerFunctions('H31')]
    procedure Report_RequestPage_TwoAppsLogNotSingleInstance()
    var
        Log: Codeunit "RPX XL31";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR31");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log= h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H31(var RP: TestRequestPage "RPX XR31")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85234 "RPX T33 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a third extension in the app of the report that only adds a field.
    [Test]
    [HandlerFunctions('H33')]
    procedure Report_RequestPage_TwoAppsAndOwnAppExtension()
    var
        Log: Codeunit "RPX XL33";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR33");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="CValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H33(var RP: TestRequestPage "RPX XR33")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85235 "RPX T34 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: SaveValues on the base request page with two extensions.
    [Test]
    [HandlerFunctions('H34')]
    procedure Report_RequestPage_TwoAppsSaveValues()
    var
        Log: Codeunit "RPX XL34";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR34");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H34(var RP: TestRequestPage "RPX XR34")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85236 "RPX T35 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: OnInit and OnQueryClosePage of the base request page run before the extension triggers.
    [Test]
    [HandlerFunctions('H35')]
    procedure Report_RequestPage_TwoAppsBaseInitAndQueryClose()
    var
        Log: Codeunit "RPX XL35";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR35");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:init;base:rp open;B:rp open;D:rp open;base:query;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H35(var RP: TestRequestPage "RPX XR35")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85237 "RPX T36 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: extension triggers run when the base request page has none.
    [Test]
    [HandlerFunctions('H36')]
    procedure Report_RequestPage_TwoAppsBaseWithoutTrigger()
    var
        Log: Codeunit "RPX XL36";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR36");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=B:rp open;D:rp open;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H36(var RP: TestRequestPage "RPX XR36")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85238 "RPX T37 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a value set by the base OnOpenPage is in the parameters.
    [Test]
    [HandlerFunctions('H37')]
    procedure Report_RequestPage_TwoAppsBaseOpenPageWritesVar()
    var
        Log: Codeunit "RPX XL37";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR37");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">true</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H37(var RP: TestRequestPage "RPX XR37")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85239 "RPX T38 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a SourceTable on the base request page changes no order.
    [Test]
    [HandlerFunctions('H38')]
    procedure Report_RequestPage_TwoAppsBaseSourceTable()
    var
        Log: Codeunit "RPX XL38";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR38");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H38(var RP: TestRequestPage "RPX XR38")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85241 "RPX T39 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: SaveValues = false on the base request page.
    [Test]
    [HandlerFunctions('H39')]
    procedure Report_RequestPage_TwoAppsBaseSaveValuesFalse()
    var
        Log: Codeunit "RPX XL39";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR39");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H39(var RP: TestRequestPage "RPX XR39")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85245 "RPX T40 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a second base field.
    [Test]
    [HandlerFunctions('H40')]
    procedure Report_RequestPage_TwoAppsBaseSecondField()
    var
        Log: Codeunit "RPX XL40";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR40");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="OtherOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H40(var RP: TestRequestPage "RPX XR40")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85246 "RPX T41 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: the anchor field inside a group.
    [Test]
    [HandlerFunctions('H41')]
    procedure Report_RequestPage_TwoAppsBaseAnchorInGroup()
    var
        Log: Codeunit "RPX XL41";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR41");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H41(var RP: TestRequestPage "RPX XR41")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85247 "RPX T42 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a base field without a caption.
    [Test]
    [HandlerFunctions('H42')]
    procedure Report_RequestPage_TwoAppsBaseFieldNoCaption()
    var
        Log: Codeunit "RPX XL42";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR42");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H42(var RP: TestRequestPage "RPX XR42")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85248 "RPX T43 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: Integer fields on the extensions.
    [Test]
    [HandlerFunctions('H43')]
    procedure Report_RequestPage_TwoAppsIntegerExtFields()
    var
        Log: Codeunit "RPX XL43";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR43");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">0</Field><Field name="DValue">0</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H43(var RP: TestRequestPage "RPX XR43")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85249 "RPX T44 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: Text fields on the extensions.
    [Test]
    [HandlerFunctions('H44')]
    procedure Report_RequestPage_TwoAppsTextExtFields()
    var
        Log: Codeunit "RPX XL44";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR44");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue" /><Field name="DValue" /></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H44(var RP: TestRequestPage "RPX XR44")
    begin
        RP.OK().Invoke();
    end;
}

codeunit 85250 "RPX T45 Tests"
{
    Subtype = Test;
    var
        Assert: Codeunit Assert;
        H: Text;

    // CLAIM: a NonDebuggable procedure called from the triggers.
    [Test]
    [HandlerFunctions('H45')]
    procedure Report_RequestPage_TwoAppsNonDebuggableCallee()
    var
        Log: Codeunit "RPX XL45";
        P: Text;
    begin
        Log.Take();
        ClearLastError();
        P := Report.RunRequestPage(Report::"RPX XR45");
        if StrPos(P, '<Options>') > 0 then P := CopyStr(P, StrPos(P, '<Options>'), StrPos(P, '</Options>') - StrPos(P, '<Options>') + 10);
        Assert.AreEqual('log=base:rp open;B:rp open;D:rp open;base:rp close;B:rp close;D:rp close; h= opts=<Options><Field name="BaseOptValue">false</Field><Field name="BValue">false</Field><Field name="DValue">false</Field></Options> err=', StrSubstNo('log=%1 h=%2 opts=%3 err=%4', Log.Take(), H, P, GetLastErrorText()), 'what BC did');
    end;

    [RequestPageHandler]
    procedure H45(var RP: TestRequestPage "RPX XR45")
    begin
        RP.OK().Invoke();
    end;
}
