// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
//
// Which "Global Triggers" events the save of a report's request page raises, and what RecRef and xRecRef carry.
// Fixtures used: testpage/page-save-global-triggers/PageSaveGlobalTriggerObjects.al
//
// Probe: written against a local BC 28.5 service tier; every literal asserted is what that tier produced.
// BC versions: 27, 28, 29 (measured on 28.5 only)
// local object: the trigger, subscriber and page shapes are under test, and the tests commit

report 84337 "REP GT Req A"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP GT Row A";
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP GT Log";
        begin
            Log.Add('qcp ' + Rec.Name + ' ' + Format(Rec.Stamp));
            exit(true);
        end;
    }
}

report 84338 "REP GT Req B"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP GT Row B";
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP GT Log";
        begin
            Log.Add('qcp ' + Rec.Name + ' ' + Format(Rec.Stamp));
            exit(true);
        end;
    }
}

report 84339 "REP GT Req C"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP GT Row C";
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP GT Log";
        begin
            Log.Add('qcp ' + Rec.Name + ' ' + Format(Rec.Stamp));
            exit(true);
        end;
    }
}

report 84340 "REP GT Req D"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP GT Row D";
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP GT Log";
        begin
            Log.Add('qcp ' + Rec.Name + ' ' + Format(Rec.Stamp));
            exit(true);
        end;
    }
}

report 84341 "REP GT Req E"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP GT Row E";
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP GT Log";
        begin
            Log.Add('qcp ' + Rec.Name + ' ' + Format(Rec.Stamp));
            exit(true);
        end;
    }
}

report 84342 "REP GT Req F"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP GT Row F";
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP GT Log";
        begin
            Log.Add('qcp ' + Rec.Name + ' ' + Format(Rec.Stamp));
            exit(true);
        end;
    }
}

report 84343 "REP GT Req G"
{
    UsageCategory = None;
    ProcessingOnly = true;
    requestpage
    {
        SourceTable = "REP GT Row G";
        layout { area(Content) { field(NameCtl; Rec.Name) { ApplicationArea = All; } } }
        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Log: Codeunit "REP GT Log";
        begin
            Log.Add('qcp ' + Rec.Name + ' ' + Format(Rec.Stamp));
            exit(true);
        end;
    }
}

codeunit 84310 "REP GT Request Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "REP GT Log";

    [Test]
    [HandlerFunctions('HndASetOK')]
    procedure Mask15_DbEvents_SetOK()
    var
        R: Record "REP GT Row A";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req A");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; DM 1/typed/0; qcp typed 0; rows 1/typed/0 2/two/0 ', S, 'Mask15_DbEvents_SetOK');
    end;

    [RequestPageHandler]
    procedure HndASetOK(var P: TestRequestPage "REP GT Req A")
    begin
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndASetCancel')]
    procedure Mask15_DbEvents_SetCancel()
    var
        R: Record "REP GT Row A";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req A");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; DM 1/typed/0; qcp typed 0; rows 1/typed/0 2/two/0 ', S, 'Mask15_DbEvents_SetCancel');
    end;

    [RequestPageHandler]
    procedure HndASetCancel(var P: TestRequestPage "REP GT Req A")
    begin
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndASetBackOK')]
    procedure Mask15_DbEvents_SetBackOK()
    var
        R: Record "REP GT Row A";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req A");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM one was one; GM 1/one/0 was 1/one/0; DM 1/one/0; qcp one 0; rows 1/one/0 2/two/0 ', S, 'Mask15_DbEvents_SetBackOK');
    end;

    [RequestPageHandler]
    procedure HndASetBackOK(var P: TestRequestPage "REP GT Req A")
    begin
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndBSetOK')]
    procedure Mask15_SetOK()
    var
        R: Record "REP GT Row B";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req B");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; qcp typed 0; rows 1/typed/0 2/two/0 ', S, 'Mask15_SetOK');
    end;

    [RequestPageHandler]
    procedure HndBSetOK(var P: TestRequestPage "REP GT Req B")
    begin
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndCSetOK')]
    procedure DbEventsOnly_SetOK()
    var
        R: Record "REP GT Row C";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req C");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; DM 1/typed/0; qcp typed 0; rows 1/typed/0 2/two/0 ', S, 'DbEventsOnly_SetOK');
    end;

    [RequestPageHandler]
    procedure HndCSetOK(var P: TestRequestPage "REP GT Req C")
    begin
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndDSetOK')]
    procedure Mask2_SetOK()
    var
        R: Record "REP GT Row D";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req D");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; qcp typed 0; rows 1/typed/0 2/two/0 ', S, 'Mask2_SetOK');
    end;

    [RequestPageHandler]
    procedure HndDSetOK(var P: TestRequestPage "REP GT Req D")
    begin
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndESetOK')]
    procedure Mask1_SetOK()
    var
        R: Record "REP GT Row E";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req E");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; qcp typed 0; rows 1/typed/0 2/two/0 ', S, 'Mask1_SetOK');
    end;

    [RequestPageHandler]
    procedure HndESetOK(var P: TestRequestPage "REP GT Req E")
    begin
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndFSetOK')]
    procedure SubscriberChangesRecRef_SetOK()
    var
        R: Record "REP GT Row F";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req F");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; DM 1/typed/7; qcp typed 7; rows 1/typed/7 2/two/0 ', S, 'SubscriberChangesRecRef_SetOK');
    end;

    [RequestPageHandler]
    procedure HndFSetOK(var P: TestRequestPage "REP GT Req F")
    begin
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndFSetCancel')]
    procedure SubscriberChangesRecRef_SetCancel()
    var
        R: Record "REP GT Row F";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req F");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; DM 1/typed/7; qcp typed 7; rows 1/typed/7 2/two/0 ', S, 'SubscriberChangesRecRef_SetCancel');
    end;

    [RequestPageHandler]
    procedure HndFSetCancel(var P: TestRequestPage "REP GT Req F")
    begin
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndFSetBackOK')]
    procedure SubscriberChangesRecRef_SetBackOK()
    var
        R: Record "REP GT Row F";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        Report.Run(Report::"REP GT Req F");
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM one was one; GM 1/one/0 was 1/one/0; DM 1/one/7; qcp one 7; rows 1/one/7 2/two/0 ', S, 'SubscriberChangesRecRef_SetBackOK');
    end;

    [RequestPageHandler]
    procedure HndFSetBackOK(var P: TestRequestPage "REP GT Req F")
    begin
        P.NameCtl.SetValue('typed');
        P.NameCtl.SetValue('one');
        Log.Add('set');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HndGSetOK')]
    procedure SubscriberErrors_SetOK()
    var
        R: Record "REP GT Row G";
        S: Text;
    begin
        R.DeleteAll();
        R.Id := 1; R.Name := 'one'; R.Insert();
        R.Id := 2; R.Name := 'two'; R.Insert();
        Commit();
        Log.Take();
        ClearLastError(); Report.Run(Report::"REP GT Req G"); Log.Add('returned err=' + GetLastErrorText());
        S := Log.Take();
        S += 'rows ';
        if R.FindSet() then repeat S += Format(R.Id) + '/' + R.Name + '/' + Format(R.Stamp) + ' '; until R.Next() = 0;
        Assert.AreEqual('set; tM typed was one; GM 1/typed/0 was 1/one/0; qcp typed 0; returned err=gm stops; rows 1/one/0 2/two/0 ', S, 'SubscriberErrors_SetOK');
    end;

    [RequestPageHandler]
    procedure HndGSetOK(var P: TestRequestPage "REP GT Req G")
    begin
        P.NameCtl.SetValue('typed');
        Log.Add('set');
        P.OK().Invoke();
    end;
}
