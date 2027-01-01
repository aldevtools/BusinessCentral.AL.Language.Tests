// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); page "LT XPH Card Def" (XRecPageChainObjects.al); XRecPageChainReadObjects.al
// Probe (al-runner issue 11090, second round): which xRec is read in code that the OnAfterInsert or OnAfterDelete trigger of a
// Location table extension runs: the OnValidate of a field it validates (with several record methods on that xRec), codeunits it
// passes Rec to (one to three calls, a local procedure, an interface), and both after the trigger or the codeunit acted on Rec.
// The insert is made by a card after a typed key, or by Insert(true) / Delete(true) in the test.
// Each run line holds the log (lines end with ##) and the stored rows (Code|Name|the five probe fields).
// Measured on BC 28.5 in a standalone app with one Location extension: xRec in that code is the trigger's xRec (blank before a card
//   insert, the caller's record for Insert(true) and Delete(true)); a whole assignment or Init on it changes only that xRec; a
//   SetRange on it filters Rec too.

codeunit 54235 "LT XPR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XPR Log";

    local procedure Start()
    var
        Loc: Record Location;
    begin
        Loc.SetFilter(Code, 'XPC*');
        Loc.DeleteAll(false);
        Log.Reset();
    end;

    local procedure ObserveRun(var Observer: Codeunit "Probe Observer")
    var
        Loc: Record Location;
        T: Text;
        Got: Text;
    begin
        Loc.SetFilter(Code, 'XPC*');
        if Loc.FindSet() then
            repeat
                T += Loc.Code + '|' + Loc.Name + '|' + Format(Loc."LT XPR Chain") + Format(Loc."LT XPR Chain X") + Format(Loc."LT XPR Chain H") + Format(Loc."LT XPR Chain N") + Format(Loc."LT XPR Chain S") + ' ; ';
            until Loc.Next() = 0;
        Got := StrSubstNo('OBS %1 STORED %2', Log.Dump(), T);
        Log.Reset();
        Observer.Observe('run', DelChr(Got, '>', ' '));
    end;

    local procedure CardInsert(Mode: Text)
    var
        Card: TestPage "LT XPH Card Def";
        Subs: Codeunit "LT XPR Subs";
    begin
        Start();
        // Bound only for the cells that validate the field with subscribers.
        if Mode.EndsWith(':sub') then
            BindSubscription(Subs);
        Log.SetMode(Mode);
        Card.OpenNew();
        Card.Code.SetValue('XPC1');
        Card.Close();
    end;

    local procedure DirectInsert(Mode: Text)
    var
        R: Record Location;
    begin
        Start();
        R.Init();
        R.Code := 'XPC1';
        R.Validate(R.Name, 'CALLER');
        Log.SetMode(Mode);
        R.Insert(true);
    end;

    local procedure DirectDelete(Mode: Text)
    var
        R: Record Location;
    begin
        Start();
        R.Init();
        R.Code := 'XPC1';
        R.Name := 'SEED';
        R.Insert(false);
        R.Get('XPC1');
        Log.SetMode(Mode);
        R.Delete(true);
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_ReadsXRec()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate reads xRec; xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:read');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V x=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_CopiesXRec()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate copies xRec; xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:copy');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V copy=|DEF|Yes f=[] ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_WritesXRecName()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate writes xRec's Name; xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:write');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V xw=|W|Yes r=XPC1|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|W|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_GetFiltersOnXRec()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate calls xRec.GetFilters; xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:getfilters');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V xf=[] ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_GetPositionOnXRec()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate calls xRec.GetPosition; xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:getposition');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V xp=Code=CONST() ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_FindOnXRec()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate calls xRec.Find('='); xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:find');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V find=No x=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_SetRangeOnXRec()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate calls xRec.SetRange; xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:setrange');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V xf=[Name: Q] rf=[Name: Q] ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_InitOnXRec()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate calls xRec.Init; xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:init');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V xinit=||Yes ## AI-end r=XPC1|DEF|Yes x=||Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_AssignsWholeXRec()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate assigns another record to xRec; xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:assignx');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V xassign=O|OTHER|Yes ## AI-end r=XPC1|DEF|Yes x=O|OTHER|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_Validate_FieldWithSubscribers()
    // CLAIM: OnAfterInsert validates an extension field whose OnValidate and subscribers run; xRec there is the trigger's xRec, blank before a card insert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('v:sub');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## SB x=|DEF|Yes r=XPC1|DEF ## S r=XPC1|DEF|Yes ## SA x=|DEF|Yes r=XPC1|DEF ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ValidateThenCodeunit_WritesXRecName()
    // CLAIM: the OnValidate run from OnAfterInsert writes xRec's Name, then passes Rec to a codeunit that reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('vc:write');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V xw=|W|Yes r=XPC1|DEF|Yes ## cu rp=|W|Yes ## AI-end r=XPC1|DEF|Yes x=|W|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ValidateThenCodeunit_AssignsWholeXRec()
    // CLAIM: the OnValidate run from OnAfterInsert assigns another record to xRec, then passes Rec to a codeunit that reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('vc:assignx');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V xassign=O|OTHER|Yes ## cu rp=O|OTHER|Yes ## AI-end r=XPC1|DEF|Yes x=O|OTHER|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ValidateThenCodeunit_InitOnXRec()
    // CLAIM: the OnValidate run from OnAfterInsert calls xRec.Init, then passes Rec to a codeunit that reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('vc:init');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## V xinit=||Yes ## cu rp=||Yes ## AI-end r=XPC1|DEF|Yes x=||Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenCodeunit_ModifyRec()
    // CLAIM: OnAfterInsert modifies Rec, then passes it to a codeunit that reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('t:modify');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu rp=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenCodeunit_GetRec()
    // CLAIM: OnAfterInsert gets Rec, then passes it to a codeunit that reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('t:get');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu rp=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenCodeunit_InitRec()
    // CLAIM: OnAfterInsert calls Init on Rec, then passes it to a codeunit that reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('t:init');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu rp=|DEF|Yes ## AI-end r=XPC1||Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenCodeunit_SetRangeOnRec()
    // CLAIM: OnAfterInsert sets a range on Rec, then passes it to a codeunit that reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('t:setrange');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu rp=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenCodeunit_AssignRecName()
    // CLAIM: OnAfterInsert assigns the Name of Rec, then passes it to a codeunit that reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('t:assign');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu rp=|DEF|Yes ## AI-end r=XPC1|ASG|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenValidate_ModifyRec()
    // CLAIM: OnAfterInsert modifies Rec, then validates a field whose OnValidate reads xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('tv:modify');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## VX r=XPC1|DEF|Yes x=|DEF|Yes rf=[] ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenValidate_GetRec()
    // CLAIM: OnAfterInsert gets Rec, then validates a field whose OnValidate reads xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('tv:get');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## VX r=XPC1|DEF|Yes x=|DEF|Yes rf=[] ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenValidate_InitRec()
    // CLAIM: OnAfterInsert calls Init on Rec, then validates a field whose OnValidate reads xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('tv:init');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## VX r=XPC1||Yes x=|DEF|Yes rf=[] ## AI-end r=XPC1||Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenValidate_SetRangeOnRec()
    // CLAIM: OnAfterInsert sets a range on Rec, then validates a field whose OnValidate reads xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('tv:setrange');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## VX r=XPC1|DEF|Yes x=|DEF|Yes rf=[Name: ZZ] ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_TriggerActsThenValidate_AssignRecName()
    // CLAIM: OnAfterInsert assigns the Name of Rec, then validates a field whose OnValidate reads xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('tv:assign');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## VX r=XPC1|ASG|Yes x=|DEF|Yes rf=[] ## AI-end r=XPC1|ASG|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_CodeunitActs_ModifyRec()
    // CLAIM: a codeunit that OnAfterInsert passes Rec to modifies its var parameter, then reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('c:modify');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu-act rp=|DEF|Yes r=XPC1|DEF rf=[] ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_CodeunitActs_GetRec()
    // CLAIM: a codeunit that OnAfterInsert passes Rec to gets its var parameter, then reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('c:get');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu-act rp=|DEF|Yes r=XPC1|DEF rf=[] ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_CodeunitActs_InitRec()
    // CLAIM: a codeunit that OnAfterInsert passes Rec to calls Init on its var parameter, then reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('c:init');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu-act rp=|DEF|Yes r=XPC1| rf=[] ## AI-end r=XPC1||Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_CodeunitActs_SetRangeOnRec()
    // CLAIM: a codeunit that OnAfterInsert passes Rec to sets a range on its var parameter, then reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('c:setrange');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu-act rp=|DEF|Yes r=XPC1|DEF rf=[Name: ZZ] ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_CodeunitActs_AssignRecName()
    // CLAIM: a codeunit that OnAfterInsert passes Rec to assigns the Name of its var parameter, then reads xRec of the table extension procedure.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('c:assign');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu-act rp=|DEF|Yes r=XPC1|ASG rf=[] ## AI-end r=XPC1|ASG|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ToCodeunit_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert passes Rec to a codeunit; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('h:1');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu rp=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ToSecondCodeunit_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert passes Rec through two codeunits; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('h:2');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu2 rp=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ViaLocalProcedure_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert passes Rec through a codeunit's local procedure; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('h:local');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## local rp=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ThreeHops_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert passes Rec through three calls; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('h:3');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu2 local rp=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ViaInterface_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert passes Rec to a codeunit through an interface; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('h:iface');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## iface rp=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ValidateThenThreeHops_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert validates a field whose OnValidate passes Rec through three calls; xRec there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('hv:3');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|DEF|Yes x=|DEF|Yes ## cu2 local rp=|DEF|Yes ## AI-end r=XPC1|DEF|Yes x=|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ValidateOnly_NoXRecRead()
    // CLAIM: OnAfterInsert validates a field whose OnValidate reads no xRec; the card insert stores the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('m:val');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS N r=XPC1|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_CodeunitOnly_NoXRecRead()
    // CLAIM: OnAfterInsert passes Rec to a codeunit that reads no xRec; the card insert stores the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('m:proc');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS noread XPC1 ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_CardInsert_AfterInsert_ValidateWithSubscribers_NoXRecRead()
    // CLAIM: OnAfterInsert validates a field with subscribers and no xRec read; the card insert stores the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        CardInsert('m:sub');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS S r=XPC1|DEF|Yes ##  STORED XPC1|DEF|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_DirectInsert_AfterInsert_ToSecondCodeunit_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert passes Rec through two codeunits; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        DirectInsert('h:2');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ## cu2 rp=XPC1|CALLER|Yes ## AI-end r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ##  STORED XPC1|CALLER|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_DirectInsert_AfterInsert_ViaLocalProcedure_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert passes Rec through a codeunit's local procedure; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        DirectInsert('h:local');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ## local rp=XPC1|CALLER|Yes ## AI-end r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ##  STORED XPC1|CALLER|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_DirectInsert_AfterInsert_ThreeHops_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert passes Rec through three calls; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        DirectInsert('h:3');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ## cu2 local rp=XPC1|CALLER|Yes ## AI-end r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ##  STORED XPC1|CALLER|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_DirectInsert_AfterInsert_ViaInterface_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert passes Rec to a codeunit through an interface; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        DirectInsert('h:iface');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ## iface rp=XPC1|CALLER|Yes ## AI-end r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ##  STORED XPC1|CALLER|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_DirectInsert_AfterInsert_ValidateThenThreeHops_XRecReadInExtProcedure()
    // CLAIM: OnAfterInsert validates a field whose OnValidate passes Rec through three calls; xRec there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        DirectInsert('hv:3');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AI r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ## cu2 local rp=XPC1|CALLER|Yes ## AI-end r=XPC1|CALLER|Yes x=XPC1|CALLER|Yes ##  STORED XPC1|CALLER|00000 ;');
        Observer.Verify();
    end;

    [Test]
    procedure XPR_DirectDelete_AfterDelete_ThreeHops_XRecReadInExtProcedure()
    // CLAIM: OnAfterDelete passes Rec through three calls; xRec of the table extension procedure there is the trigger's xRec.
    var
        Observer: Codeunit "Probe Observer";
    begin
        DirectDelete('h:3');
        ObserveRun(Observer);
        Observer.Expect('run', 'OBS AD r=XPC1|SEED|Yes x=XPC1|SEED|Yes ## cu2 local rp=XPC1|SEED|Yes ## AD-end r=XPC1|SEED|Yes x=XPC1|SEED|Yes ##  STORED');
        Observer.Verify();
    end;
}
