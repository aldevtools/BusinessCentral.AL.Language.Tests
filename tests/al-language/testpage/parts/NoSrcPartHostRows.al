// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: NoSrcPartHostRowsObjects.al
// al-runner issue 11548: a host page whose parts have NO SourceTable moves to another record, or a filter is set on it.
// Cells beside NoSrcPartHostMove.al: List and Worksheet hosts, Last, Previous, a host filter, two GoToKeys on a Document.
// "log" lists the part triggers since the test started; each expected string was observed on a BC 28.5 container.

codeunit 59418 "LT SLH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure List_GoToKey_Fresh()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' gk=' + Format(H.GoToKey(2));
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' gk=Yes stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, GoToKey Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure List_GoToKey_Set()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' gk=' + Format(H.GoToKey(2));
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' gk=Yes stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, GoToKey Set: the parts without a source table are not read');
    end;

    [Test]
    procedure List_GoToRecord_Fresh()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Head.Get(2);
        H.GoToRecord(Head);
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, GoToRecord Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure List_GoToRecord_Set()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Head.Get(2);
        H.GoToRecord(Head);
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, GoToRecord Set: the parts without a source table are not read');
    end;

    [Test]
    procedure List_First_Fresh()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' first=' + Format(H.First());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' first=Yes stored0=D1 no=1 d=D1 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, First Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure List_First_Set()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' first=' + Format(H.First());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' first=Yes stored0=D1 no=1 d=D1 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, First Set: the parts without a source table are not read');
    end;

    [Test]
    procedure List_Next_Fresh()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' next=' + Format(H.Next());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' next=Yes stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, Next Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure List_Next_Set()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' next=' + Format(H.Next());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' next=Yes stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, Next Set: the parts without a source table are not read');
    end;

    [Test]
    procedure List_Last_Fresh()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' last=' + Format(H.Last());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes stored0=D1 no=3 d=D3 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, Last Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure List_Last_Set()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' last=' + Format(H.Last());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes stored0=D1 no=3 d=D3 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, Last Set: the parts without a source table are not read');
    end;

    [Test]
    procedure List_Previous_Fresh()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' last=' + Format(H.Last());
        Out += ' prev=' + Format(H.Previous());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes prev=Yes stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, Previous Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure List_Previous_Set()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' last=' + Format(H.Last());
        Out += ' prev=' + Format(H.Previous());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes prev=Yes stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, Previous Set: the parts without a source table are not read');
    end;

    [Test]
    procedure List_Filter_Fresh()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.Filter.SetFilter("No.", '2..');
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, Filter Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure List_Filter_Set()
    var
        H: TestPage "LT SLH List";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        H.Filter.SetFilter("No.", '2..');
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'List host, Filter Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_GoToKey_Fresh()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' gk=' + Format(H.GoToKey(2));
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' gk=Yes stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, GoToKey Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_GoToKey_Set()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' gk=' + Format(H.GoToKey(2));
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' gk=Yes stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, GoToKey Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_GoToRecord_Fresh()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Head.Get(2);
        H.GoToRecord(Head);
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, GoToRecord Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_GoToRecord_Set()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Head.Get(2);
        H.GoToRecord(Head);
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, GoToRecord Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_First_Fresh()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' first=' + Format(H.First());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' first=Yes stored0=D1 no=1 d=D1 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, First Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_First_Set()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' first=' + Format(H.First());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' first=Yes stored0=D1 no=1 d=D1 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, First Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_Next_Fresh()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' next=' + Format(H.Next());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' next=Yes stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, Next Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_Next_Set()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' next=' + Format(H.Next());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' next=Yes stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, Next Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_Last_Fresh()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' last=' + Format(H.Last());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes stored0=D1 no=3 d=D3 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, Last Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_Last_Set()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' last=' + Format(H.Last());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes stored0=D1 no=3 d=D3 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, Last Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_Previous_Fresh()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' last=' + Format(H.Last());
        Out += ' prev=' + Format(H.Previous());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes prev=Yes stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, Previous Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_Previous_Set()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' last=' + Format(H.Last());
        Out += ' prev=' + Format(H.Previous());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes prev=Yes stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, Previous Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_Filter_Fresh()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.Filter.SetFilter("No.", '2..');
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, Filter Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Worksheet_Filter_Set()
    var
        H: TestPage "LT SLH Worksheet";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        H.Filter.SetFilter("No.", '2..');
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Worksheet host, Filter Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Card_Last_Fresh()
    var
        H: TestPage "LT SLH Card";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' last=' + Format(H.Last());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes stored0=D1 no=3 d=D3 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Card host, Last Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Card_Last_Set()
    var
        H: TestPage "LT SLH Card";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' last=' + Format(H.Last());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes stored0=D1 no=3 d=D3 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Card host, Last Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Card_Previous_Fresh()
    var
        H: TestPage "LT SLH Card";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' last=' + Format(H.Last());
        Out += ' prev=' + Format(H.Previous());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes prev=Yes stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Card host, Previous Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Card_Previous_Set()
    var
        H: TestPage "LT SLH Card";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' last=' + Format(H.Last());
        Out += ' prev=' + Format(H.Previous());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes prev=Yes stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Card host, Previous Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Card_Filter_Fresh()
    var
        H: TestPage "LT SLH Card";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.Filter.SetFilter("No.", '2..');
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Card host, Filter Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Card_Filter_Set()
    var
        H: TestPage "LT SLH Card";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        H.Filter.SetFilter("No.", '2..');
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Card host, Filter Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Document_Last_Fresh()
    var
        H: TestPage "LT SLH Document";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' last=' + Format(H.Last());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes stored0=D1 no=3 d=D3 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Document host, Last Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Document_Last_Set()
    var
        H: TestPage "LT SLH Document";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' last=' + Format(H.Last());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes stored0=D1 no=3 d=D3 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Document host, Last Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Document_Previous_Fresh()
    var
        H: TestPage "LT SLH Document";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' last=' + Format(H.Last());
        Out += ' prev=' + Format(H.Previous());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes prev=Yes stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Document host, Previous Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Document_Previous_Set()
    var
        H: TestPage "LT SLH Document";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        Out += ' last=' + Format(H.Last());
        Out += ' prev=' + Format(H.Previous());
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' last=Yes prev=Yes stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Document host, Previous Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Document_Filter_Fresh()
    var
        H: TestPage "LT SLH Document";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.Filter.SetFilter("No.", '2..');
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Document host, Filter Fresh: the parts without a source table are not read');
    end;

    [Test]
    procedure Document_Filter_Set()
    var
        H: TestPage "LT SLH Document";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        H.LP.V.SetValue('l');
        H.CP.V.SetValue('c');
        H.Filter.SetFilter("No.", '2..');
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' stored0=D1 no=2 d=D2 lp=l cp=c log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Document host, Filter Set: the parts without a source table are not read');
    end;

    [Test]
    procedure Document_GoToKeyTwice()
    var
        H: TestPage "LT SLH Document";
        Head: Record "LT SLH Head";
        Trace: Codeunit "LT SLH Trace";
        Out: Text;
        i: Integer;
    begin
        Head.DeleteAll();
        for i := 1 to 3 do begin Head."No." := i; Head.Descr := 'D' + Format(i); Head.Insert(); end;
        Trace.Reset();
        H.OpenView();
        Out += ' gk=' + Format(H.GoToKey(2));
        Out += ' gk=' + Format(H.GoToKey(3));
        if Head.Get(1) then Out += ' stored0=' + Head.Descr; Out += ' no=' + H."No.".Value + ' d=' + H.Descr.Value; Out += ' lp=' + H.LP.V.Value + ' cp=' + H.CP.V.Value + ' log=' + Trace.Get(); if Head.Get(1) then Out += ' stored1=' + Head.Descr;
        Assert.AreEqual(' gk=Yes gk=Yes stored0=D1 no=3 d=D3 lp= cp= log=lp.open;cp.open;lp.agcr;cp.agcr; stored1=D1', Out, 'Document host, GoToKeyTwice: the parts without a source table are not read');
    end;
}
