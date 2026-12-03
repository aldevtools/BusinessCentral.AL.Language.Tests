// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT AI Row / LT AI Log Mgt (AiFixtures.al); own pages 86700 - 86702
// Probe: writer QG (runtime PR 380, lane-old-fails). AiListOrderTests.al:208 shows that an action right after a GoToKey on a list with
//        OnAfterGetRecord but no OnAfterGetCurrRecord reads the row twice before its trigger. Here: which next call after such a GoToKey
//        reads the row again: a field Value read, SetValue, Close, Previous, a RunObject action, an action without CurrPage.Update, an action
//        after a field read or SetValue, and OK in a lookup handler. Each test runs on a page with only OnAfterGetRecord (Plain) and on one
//        that also has OnFindRecord and OnNextRecord (Nav).
// Log format as AiFixtures.al: F:<Which>=<found> = OnFindRecord, N:<Steps>=<moved> = OnNextRecord, R:<no> = OnAfterGetRecord, A:<name> = an action
//        step, T:open = the RunObject target opened, H:<step> = a step of the lookup handler.
// BC versions: 27.0+

page 86700 "LT QG GoToKey Plain"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "ALT Shape 26";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Log: Codeunit "LT AI Log Mgt";
                begin
                    Log.Add('A:act=' + Rec."No.");
                end;
            }
            action(UpdAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Log: Codeunit "LT AI Log Mgt";
                begin
                    Log.Add('A:update');
                    CurrPage.Update(false);
                    Log.Add('A:done');
                end;
            }
            action(OpenTarget)
            {
                ApplicationArea = All;
                RunObject = page "LT QG GoToKey Target";
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

page 86701 "LT QG GoToKey Nav"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "ALT Shape 26";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Log: Codeunit "LT AI Log Mgt";
                begin
                    Log.Add('A:act=' + Rec."No.");
                end;
            }
            action(UpdAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Log: Codeunit "LT AI Log Mgt";
                begin
                    Log.Add('A:update');
                    CurrPage.Update(false);
                    Log.Add('A:done');
                end;
            }
            action(OpenTarget)
            {
                ApplicationArea = All;
                RunObject = page "LT QG GoToKey Target";
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "LT AI Log Mgt";
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F:' + Which + '=' + Format(Found));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "LT AI Log Mgt";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N:' + Format(Steps) + '=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

page 86702 "LT QG GoToKey Target"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    trigger OnOpenPage()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('T:open');
    end;
}

codeunit 86703 "LT QG GoToKey Next Call"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT AI Log Mgt";
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        PageLog: Codeunit "Probe TestPage Log";

    local procedure Start()
    begin
        Log.Seed(6);
        Log.Clear();
    end;

    [PageHandler]
    procedure TargetHandler(var Target: TestPage "LT QG GoToKey Target")
    begin
        Log.Add('H:target');
        Target.Close();
    end;

    [ModalPageHandler]
    procedure PlainLookupHandler(var P: TestPage "LT QG GoToKey Plain")
    begin
        Log.Add('H:opened');
        P.GoToKey('R1003');
        Log.Add('H:goto');
        P.OK().Invoke();
        Log.Add('H:ok');
    end;

    [ModalPageHandler]
    procedure NavLookupHandler(var P: TestPage "LT QG GoToKey Nav")
    begin
        Log.Add('H:opened');
        P.GoToKey('R1003');
        Log.Add('H:goto');
        P.OK().Invoke();
        Log.Add('H:ok');
    end;

    [ModalPageHandler]
    procedure PlainLookupValueHandler(var P: TestPage "LT QG GoToKey Plain")
    begin
        Log.Add('H:opened');
        P.GoToKey('R1003');
        Log.Add('H:goto');
        Log.Add('H:value=' + P.NoCtl.Value());
        P.OK().Invoke();
        Log.Add('H:ok');
    end;

    // ---- Plain: OnAfterGetRecord only ----

    [Test]
    procedure Plain_GoToKey_ThenValueRead()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Plain";
    begin
        Start();
        P.OpenView();
        Log.Clear();
        Observer.Observe('goto', Format(P.GoToKey('R1003')));
        Observer.Observe('goto_log', Log.Dump());
        Log.Clear();
        Observer.Observe('no', P.NoCtl.Value());
        Observer.Observe('no_log', Log.Dump());
        Log.Clear();
        Observer.Observe('qty', P.QtyCtl.Value());
        Observer.Observe('qty_log', Log.Dump());
        Log.Clear();
        P.Close();
        Observer.Observe('close_log', Log.Dump());
        Observer.Expect('goto', 'Yes');
        Observer.Expect('goto_log', '');
        Observer.Expect('no', 'R1003');
        Observer.Expect('no_log', '');
        Observer.Expect('qty', '3');
        Observer.Expect('qty_log', '');
        Observer.Expect('close_log', 'R:R1003');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_GoToKey_ThenSetValue_ThenAction()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Plain";
    begin
        Start();
        P.OpenEdit();
        P.GoToKey('R1003');
        Log.Clear();
        P.QtyCtl.SetValue(33);
        Observer.Observe('setvalue_log', Log.Dump());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        Log.Clear();
        P.Close();
        Observer.Observe('close_log', Log.Dump());
        Observer.Expect('setvalue_log', '');
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;R:R1003;R:R1004;R:R1005;R:R1006;R:R1003;R:R1002;R:R1001');
        Observer.Expect('close_log', 'R:R1003');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_GoToKey_ThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Plain";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        P.Close();
        Observer.Observe('close_log', Log.Dump());
        Observer.Expect('close_log', 'R:R1003');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_GoToKey_ThenPrevious()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Plain";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('previous_log', Log.Dump());
        Log.Clear();
        Observer.Observe('no', P.NoCtl.Value());
        Observer.Observe('no_log', Log.Dump());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        P.Close();
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('no', 'R1002');
        Observer.Expect('no_log', '');
        Observer.Expect('action_log', 'R:R1002;R:R1002;A:act=R1002;R:R1002;R:R1002;R:R1003;R:R1004;R:R1005;R:R1006;R:R1002;R:R1001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Plain_GoToKey_ThenRunObjectAction()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Plain";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        P.OpenTarget.Invoke();
        Observer.Observe('runobject_log', Log.Dump());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        P.Close();
        Observer.Expect('runobject_log', 'T:open;H:target');
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;R:R1003;R:R1004;R:R1005;R:R1006;R:R1003;R:R1002;R:R1001');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_GoToKey_ThenActionWithoutUpdate_Twice()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Plain";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('second_action_log', Log.Dump());
        P.Close();
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;R:R1003;R:R1004;R:R1005;R:R1006;R:R1003;R:R1002;R:R1001');
        Observer.Expect('second_action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;R:R1003;R:R1004;R:R1005;R:R1006;R:R1003;R:R1002;R:R1001');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_GoToKey_ThenValueRead_ThenAction()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Plain";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        Observer.Observe('no', P.NoCtl.Value());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        P.Close();
        Observer.Expect('no', 'R1003');
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;R:R1003;R:R1004;R:R1005;R:R1006;R:R1003;R:R1002;R:R1001');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_GoToKey_ThenValueRead_ThenUpdateAction()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Plain";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Observer.Observe('no', P.NoCtl.Value());
        Log.Clear();
        P.UpdAct.Invoke();
        Observer.Observe('action_log', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('no', 'R1003');
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:update;A:done;R:R1003;R:R1003;R:R1004;R:R1005;R:R1006;R:R1003;R:R1002;R:R1001');
        Observer.Expect('current', 'R1003');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupHandler')]
    procedure Plain_LookupHandler_GoToKey_ThenOK()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Shape 26";
        P: Page "LT QG GoToKey Plain";
    begin
        Start();
        P.LookupMode(true);
        Observer.Observe('action', Format(P.RunModal()));
        Observer.Observe('log', Log.Dump());
        P.GetRecord(Row);
        Observer.Observe('selected', Row."No.");
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'R:R1001;R:R1002;R:R1003;R:R1004;R:R1005;R:R1006;R:R1001;H:opened;H:goto;R:R1003;H:ok');
        Observer.Expect('selected', 'R1003');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainLookupValueHandler')]
    procedure Plain_LookupHandler_GoToKey_ValueRead_ThenOK()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Shape 26";
        P: Page "LT QG GoToKey Plain";
    begin
        Start();
        P.LookupMode(true);
        Observer.Observe('action', Format(P.RunModal()));
        Observer.Observe('log', Log.Dump());
        P.GetRecord(Row);
        Observer.Observe('selected', Row."No.");
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'R:R1001;R:R1002;R:R1003;R:R1004;R:R1005;R:R1006;R:R1001;H:opened;H:goto;H:value=R1003;R:R1003;H:ok');
        Observer.Expect('selected', 'R1003');
        Observer.Verify();
    end;

    // ---- Nav: OnFindRecord, OnNextRecord and OnAfterGetRecord ----

    [Test]
    procedure Nav_GoToKey_ThenValueRead()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Nav";
    begin
        Start();
        P.OpenView();
        Log.Clear();
        Observer.Observe('goto', Format(P.GoToKey('R1003')));
        Observer.Observe('goto_log', Log.Dump());
        Log.Clear();
        Observer.Observe('no', P.NoCtl.Value());
        Observer.Observe('no_log', Log.Dump());
        Log.Clear();
        Observer.Observe('qty', P.QtyCtl.Value());
        Observer.Observe('qty_log', Log.Dump());
        Log.Clear();
        P.Close();
        Observer.Observe('close_log', Log.Dump());
        Observer.Expect('goto', 'Yes');
        Observer.Expect('goto_log', '');
        Observer.Expect('no', 'R1003');
        Observer.Expect('no_log', '');
        Observer.Expect('qty', '3');
        Observer.Expect('qty_log', '');
        Observer.Expect('close_log', 'R:R1003');
        Observer.Verify();
    end;

    [Test]
    procedure Nav_GoToKey_ThenSetValue_ThenAction()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Nav";
    begin
        Start();
        P.OpenEdit();
        P.GoToKey('R1003');
        Log.Clear();
        P.QtyCtl.SetValue(33);
        Observer.Observe('setvalue_log', Log.Dump());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        Log.Clear();
        P.Close();
        Observer.Observe('close_log', Log.Dump());
        Observer.Expect('setvalue_log', '');
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;F:=>=Yes;R:R1003;N:1=1;R:R1004;N:1=1;R:R1005;N:1=1;R:R1006;N:1=0;R:R1003;N:-1=-1;R:R1002;N:-1=-1;R:R1001;N:-1=0');
        Observer.Expect('close_log', 'R:R1003');
        Observer.Verify();
    end;

    [Test]
    procedure Nav_GoToKey_ThenClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Nav";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        P.Close();
        Observer.Observe('close_log', Log.Dump());
        Observer.Expect('close_log', 'R:R1003');
        Observer.Verify();
    end;

    [Test]
    procedure Nav_GoToKey_ThenPrevious()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Nav";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('previous_log', Log.Dump());
        Log.Clear();
        Observer.Observe('no', P.NoCtl.Value());
        Observer.Observe('no_log', Log.Dump());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        P.Close();
        Observer.Expect('previous', 'Yes');
        Observer.Expect('previous_log', '');
        Observer.Expect('no', 'R1002');
        Observer.Expect('no_log', '');
        Observer.Expect('action_log', 'R:R1002;R:R1002;A:act=R1002;R:R1002;F:=>=Yes;R:R1002;N:1=1;R:R1003;N:1=1;R:R1004;N:1=1;R:R1005;N:1=1;R:R1006;N:1=0;R:R1002;N:-1=-1;R:R1001;N:-1=0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TargetHandler')]
    procedure Nav_GoToKey_ThenRunObjectAction()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Nav";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        P.OpenTarget.Invoke();
        Observer.Observe('runobject_log', Log.Dump());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        P.Close();
        Observer.Expect('runobject_log', 'T:open;H:target');
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;F:=>=Yes;R:R1003;N:1=1;R:R1004;N:1=1;R:R1005;N:1=1;R:R1006;N:1=0;R:R1003;N:-1=-1;R:R1002;N:-1=-1;R:R1001;N:-1=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nav_GoToKey_ThenActionWithoutUpdate_Twice()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Nav";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('second_action_log', Log.Dump());
        P.Close();
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;F:=>=Yes;R:R1003;N:1=1;R:R1004;N:1=1;R:R1005;N:1=1;R:R1006;N:1=0;R:R1003;N:-1=-1;R:R1002;N:-1=-1;R:R1001;N:-1=0');
        Observer.Expect('second_action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;F:=>=Yes;R:R1003;N:1=1;R:R1004;N:1=1;R:R1005;N:1=1;R:R1006;N:1=0;R:R1003;N:-1=-1;R:R1002;N:-1=-1;R:R1001;N:-1=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nav_GoToKey_ThenValueRead_ThenAction()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Nav";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Log.Clear();
        Observer.Observe('no', P.NoCtl.Value());
        Log.Clear();
        P.Act.Invoke();
        Observer.Observe('action_log', Log.Dump());
        P.Close();
        Observer.Expect('no', 'R1003');
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:act=R1003;R:R1003;F:=>=Yes;R:R1003;N:1=1;R:R1004;N:1=1;R:R1005;N:1=1;R:R1006;N:1=0;R:R1003;N:-1=-1;R:R1002;N:-1=-1;R:R1001;N:-1=0');
        Observer.Verify();
    end;

    [Test]
    procedure Nav_GoToKey_ThenValueRead_ThenUpdateAction()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "LT QG GoToKey Nav";
    begin
        Start();
        P.OpenView();
        P.GoToKey('R1003');
        Observer.Observe('no', P.NoCtl.Value());
        Log.Clear();
        P.UpdAct.Invoke();
        Observer.Observe('action_log', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        P.Close();
        Observer.Expect('no', 'R1003');
        Observer.Expect('action_log', 'R:R1003;R:R1003;A:update;A:done;R:R1003;F:=>=Yes;R:R1003;N:1=1;R:R1004;N:1=1;R:R1005;N:1=1;R:R1006;N:1=0;R:R1003;N:-1=-1;R:R1002;N:-1=-1;R:R1001;N:-1=0');
        Observer.Expect('current', 'R1003');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NavLookupHandler')]
    procedure Nav_LookupHandler_GoToKey_ThenOK()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Shape 26";
        P: Page "LT QG GoToKey Nav";
    begin
        Start();
        P.LookupMode(true);
        Observer.Observe('action', Format(P.RunModal()));
        Observer.Observe('log', Log.Dump());
        P.GetRecord(Row);
        Observer.Observe('selected', Row."No.");
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F:=>=Yes;R:R1001;N:1=1;R:R1002;N:1=1;R:R1003;N:1=1;R:R1004;N:1=1;R:R1005;N:1=1;R:R1006;N:1=0;R:R1001;N:-1=0;H:opened;H:goto;R:R1003;H:ok');
        Observer.Expect('selected', 'R1003');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        ALTUniversal: Record "ALT Universal";
        EntryNo: Integer;
    begin
        Cleanup.Initialize();
        for EntryNo := 1 to 60 do begin
            ALTUniversal.Init();
            ALTUniversal."Entry No." := EntryNo;
            ALTUniversal."Text Field" := 'row' + Format(EntryNo);
            ALTUniversal."Amount Field" := EntryNo;
            case EntryNo of
                1:
                    begin
                        ALTUniversal."Decimal Field" := -5;
                        ALTUniversal."Duration Field" := -90061001;
                        Evaluate(ALTUniversal."Guid Field", '{ABCDEF01-2345-6789-ABCD-EF0123456789}');
                    end;
                2:
                    ALTUniversal."Decimal Field" := 0;
                3:
                    ALTUniversal."Decimal Field" := 7;
            end;
            ALTUniversal.Insert();
        end;
        Commit();
        PageLog.Take();
    end;

    local procedure Rows(Entries: Text): Text
    var
        Parts: List of [Text];
        Part: Text;
        Result: Text;
    begin
        Parts := Entries.Split(';');
        foreach Part in Parts do
            if Part <> '' then
                Result += Part.Replace('AGR(', '').Replace(')', '') + ' ';
        exit(Result);
    end;

    [Test]
    procedure TestPage_List_Window_IsRepopulatedAroundAGoToKeyOutsideIt()
    // CLAIM: opening reads rows 1-20 and then the current row again; a GoToKey inside the window reads nothing; one outside reads a new window of about 22 rows starting 11 before the target; rows already read are not read again.
    var
        List: TestPage "Probe TP List";
    begin
        Initialize();
        PageLog.Take();

        List.OpenView();
        Assert.AreEqual('1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 1 ', Rows(PageLog.Take()), 'open');

        List.GoToKey(3);
        Assert.AreEqual('', Rows(PageLog.Take()), 'inside the window');

        List.GoToKey(30);
        Assert.AreEqual('19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 ', Rows(PageLog.Take()), 'row 30');

        List.GoToKey(60);
        Assert.AreEqual('39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 59 60 ', Rows(PageLog.Take()), 'row 60 (the last row, read twice at the end)');

        List.GoToKey(2);
        Assert.AreEqual('', Rows(PageLog.Take()), 'going back to a row that was read');
        List.Last();
        List.First();
        Assert.AreEqual('', Rows(PageLog.Take()), 'Last and First');
        Assert.IsFalse(List.GoToKey(999), 'a miss');
        Assert.AreEqual('', Rows(PageLog.Take()), 'a miss reads nothing');
        List.Close();
    end;
}
