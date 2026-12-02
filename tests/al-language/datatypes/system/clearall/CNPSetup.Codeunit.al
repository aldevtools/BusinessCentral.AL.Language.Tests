// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "CKK Row" (table 86270) of ClearSharedCodeunitGlobalKinds.al; own objects 88423 to 88430
// Probe: ClearAll in a test codeunit whose global holds the "sale" store of a point-of-sale tree, while a SingleInstance session
// holds the same store and the same nested nodes. The tree:
// - "CNP Sale" (the store): 3 records, ThisSale (a link to itself), Setup, FrontEnd, SaleLine, PaymentLine, Booleans, Decimals, Text.
// - "CNP Setup": 2 records, 2 Booleans. "CNP Stack": a List of [Integer] and Labels.
// - "CNP Front": the SingleInstance "CNP Session" (so two levels below the store), a List of [Text], two "CNP Stack", a Variant,
//   Boolean, Integer, Text, Labels.
// - "CNP Line" and "CNP Pay": records, back links to Sale, Setup and FrontEnd, Labels (with and without Comment), Boolean,
//   Decimal (Line), two Code[20] (Pay).
// - "CNP Session" (SingleInstance): Unit record, FrontEnd, Sale, Setup, a Dictionary of [Text, Integer], a temporary record,
//   Boolean. StartTransaction calls Sale.InitializeNewSale(Unit, FrontEnd, Setup, Sale), which keeps FrontEnd, Setup and itself
//   (ThisSale) and passes ThisSale, Setup and FrontEnd to SaleLine.Init and PaymentLine.Init: Setup and FrontEnd are then shared by
//   Session, Sale, SaleLine and PaymentLine; Sale by Session, Sale.ThisSale, SaleLine and PaymentLine.
// - The test codeunit holds Session and Sale (from Session.GetSale) in globals, plus a Boolean and a record.
// Readings after the test's ClearAll go through a new variable of the SingleInstance session (Read(path): each node, each back
// link, the Variant, the List, the session itself), through a test local that holds the sale line, and through the test globals.
// Neighbors: nothing written after StartTransaction; the session's own Constructor (Clear of every session global, then
// re-initialize) right after the ClearAll; the Variant holding an Integer, the store, the shared Setup, or never assigned;
// Clear(Sale) instead of ClearAll; ClearAll as the last statement of one test, read by the next test. al-runner issue 9657.
// What BC did (observed on local BC 27.5, 28.5 and 29.0, the same values on all three): the test's ClearAll clears the shared Sale
// instance and every nested non-SingleInstance node reached from it (Sale, Sale.ThisSale, Setup, Front with its List, Stacks and
// Variant, Line, Pay all read defaults through the session), while the SingleInstance session keeps its own globals
// (session[40,true,1,1,...]). The test local holding the Line reads the cleared Line. Clear(Sale) alone clears nothing shared.
// The next test after a trailing ClearAll reads the same cleared tree.
// BC versions: 27, 28, 29
codeunit 88423 "CNP Setup"
{
    var
        Unit: Record "CKK Row";
        Profile: Record "CKK Row";
        Ready: Boolean;
        Written: Boolean;

    procedure Initialize()
    begin
        Unit."No." := 31;
        Profile.SetRange("No.", 32);
        Ready := true;
    end;

    procedure SetAll(V: Integer)
    begin
        Unit."No." := V;
        Profile.SetRange("No.", V);
        Written := true;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('setup[%1,%2,%3,%4]', Unit."No.", Profile.GetFilters(), Format(Ready, 0, 9), Format(Written, 0, 9)));
    end;
}

codeunit 88424 "CNP Stack"
{
    var
        Items: List of [Integer];
        SLbl: Label 'stack label', Comment = 'a comment';
        SPlain: Label 'stack plain';

    procedure Push(V: Integer)
    begin
        Items.Add(V);
    end;

    procedure State(): Text
    var
        Last: Integer;
    begin
        if Items.Count() > 0 then
            Last := Items.Get(Items.Count());
        exit(StrSubstNo('stack[%1,%2,%3,%4]', Items.Count(), Last, SLbl, SPlain));
    end;
}

codeunit 88425 "CNP Session"
{
    SingleInstance = true;

    var
        Unit: Record "CKK Row";
        FrontEnd: Codeunit "CNP Front";
        Sale: Codeunit "CNP Sale";
        Setup: Codeunit "CNP Setup";
        ActionState: Dictionary of [Text, Integer];
        TempActions: Record "CKK Row" temporary;
        Started: Boolean;
        SessionLbl: Label 'session label', Comment = 'a comment';

    procedure Constructor()
    begin
        ResetGlobals();
        FrontEnd.Initialize();
        Setup.Initialize();
        Unit."No." := 40;
    end;

    procedure ResetGlobals()
    begin
        Clear(Unit);
        Clear(FrontEnd);
        Clear(Sale);
        Clear(Setup);
        Clear(ActionState);
        Clear(Started);
    end;

    procedure StartPOSSession()
    begin
        Sale.InitializeAtLogin(Unit, Setup);
        ActionState.Set('login', 1);
        if not TempActions.Get(1) then begin
            TempActions."No." := 1;
            TempActions.Insert();
        end;
        Started := true;
    end;

    procedure StartTransaction()
    begin
        Sale.InitializeNewSale(Unit, FrontEnd, Setup, Sale);
    end;

    procedure GetSale(var SaleOut: Codeunit "CNP Sale")
    begin
        SaleOut := Sale;
    end;

    procedure GetSaleLine(var SaleLineOut: Codeunit "CNP Line")
    var
        PaymentLineOut: Codeunit "CNP Pay";
    begin
        Sale.GetContext(SaleLineOut, PaymentLineOut);
    end;

    procedure GetFrontEnd(var FrontEndOut: Codeunit "CNP Front")
    begin
        FrontEndOut := FrontEnd;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('session[%1,%2,%3,%4,%5]', Unit."No.", Format(Started, 0, 9), ActionState.Count(), TempActions.Count(), SessionLbl));
    end;

    procedure Read(Path: Text): Text
    begin
        case Path of
            'session':
                exit(State());
            'front', 'front.session', 'front.payload':
                exit(FrontEnd.Read(Path));
            'setup':
                exit(Setup.State());
            else
                exit(Sale.Read(Path));
        end;
    end;
}

codeunit 88426 "CNP Front"
{
    var
        POSSession: Codeunit "CNP Session";
        Names: List of [Text];
        LabelStack: Codeunit "CNP Stack";
        IntStack: Codeunit "CNP Stack";
        Payload: Variant;
        PayloadKind: Text;
        Initialized: Boolean;
        Counter: Integer;
        LastText: Text;
        FLbl: Label 'front label', Comment = 'a comment';
        FPlain: Label 'front plain';

    procedure Initialize()
    begin
        Initialized := true;
        Names.Add('init');
    end;

    procedure StartTransaction(var SaleRec: Record "CKK Row")
    begin
        Names.Add('sale' + Format(SaleRec."No."));
        LabelStack.Push(SaleRec."No.");
        IntStack.Push(1);
        Counter += 1;
        LastText := 'started';
    end;

    procedure SetText(V: Text)
    begin
        LastText := V;
        Names.Add(V);
        IntStack.Push(StrLen(V));
    end;

    procedure SetPayloadInteger(V: Integer)
    begin
        Payload := V;
        PayloadKind := 'int';
    end;

    procedure SetPayloadSale(var S: Codeunit "CNP Sale")
    begin
        Payload := S;
        PayloadKind := 'sale';
    end;

    procedure SetPayloadSetup(var S: Codeunit "CNP Setup")
    begin
        Payload := S;
        PayloadKind := 'setup';
    end;

    procedure State(): Text
    var
        Joined: Text;
        Name: Text;
    begin
        foreach Name in Names do
            Joined += Name + ';';
        exit(StrSubstNo('front[%1,%2,%3,%4,%5,%6]', Format(Initialized, 0, 9), Joined, Counter, LastText, FLbl, FPlain)
            + LabelStack.State() + IntStack.State());
    end;

    procedure PayloadState(): Text
    var
        S: Codeunit "CNP Sale";
        U: Codeunit "CNP Setup";
    begin
        if Payload.IsInteger() then
            exit(StrSubstNo('int:%1;kind:%2', Format(Payload), PayloadKind));
        if Payload.IsCodeunit() then begin
            if PayloadKind = 'sale' then begin
                S := Payload;
                exit('sale:' + S.Read('sale'));
            end;
            if PayloadKind = 'setup' then begin
                U := Payload;
                exit('setup:' + U.State());
            end;
            exit('codeunit;kind:' + PayloadKind);
        end;
        exit(StrSubstNo('other:%1;kind:%2', Format(Payload), PayloadKind));
    end;

    procedure Read(Path: Text): Text
    begin
        case Path of
            'front.session':
                exit(POSSession.State());
            'front.payload':
                exit(PayloadState());
            else
                exit(State());
        end;
    end;
}

codeunit 88427 "CNP Line"
{
    var
        Rec: Record "CKK Row";
        PriceRec: Record "CKK Row";
        ViewRec: Record "CKK Row";
        Sale: Codeunit "CNP Sale";
        Setup: Codeunit "CNP Setup";
        FrontEnd: Codeunit "CNP Front";
        LLbl: Label 'line label', Comment = 'a comment';
        LPlain: Label 'line plain';
        Deferred: Boolean;
        Price: Decimal;

    procedure Init(No: Integer; SaleIn: Codeunit "CNP Sale"; SetupIn: Codeunit "CNP Setup"; FrontEndIn: Codeunit "CNP Front")
    begin
        Clear(Rec);
        Clear(Sale);
        Rec.SetRange("No.", No);
        ViewRec.Txt := 'line';
        Sale := SaleIn;
        Setup := SetupIn;
        FrontEnd := FrontEndIn;
    end;

    procedure SetPrice(V: Decimal)
    begin
        Price := V;
        Deferred := true;
        PriceRec."No." := 7;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('line[%1,%2,%3,%4,%5,%6,%7]', Rec.GetFilters(), PriceRec."No.", ViewRec.Txt, Format(Deferred, 0, 9), Format(Price, 0, 9), LLbl, LPlain));
    end;

    procedure Read(Path: Text): Text
    begin
        case Path of
            'line.sale':
                exit(Sale.Read('sale'));
            'line.setup':
                exit(Setup.State());
            'line.front':
                exit(FrontEnd.State());
            else
                exit(State());
        end;
    end;
}

codeunit 88428 "CNP Pay"
{
    var
        Rec: Record "CKK Row";
        MethodRec: Record "CKK Row";
        Sale: Codeunit "CNP Sale";
        Setup: Codeunit "CNP Setup";
        FrontEnd: Codeunit "CNP Front";
        RegisterCode: Code[20];
        MethodCode: Code[20];
        PLbl: Label 'pay label', Comment = 'a comment';
        PPlain: Label 'pay plain';
        Flag: Boolean;

    procedure Init(No: Integer; SaleIn: Codeunit "CNP Sale"; SetupIn: Codeunit "CNP Setup"; FrontEndIn: Codeunit "CNP Front")
    begin
        Clear(Rec);
        Rec.SetRange("No.", No);
        RegisterCode := 'C' + Format(No);
        Sale := SaleIn;
        Setup := SetupIn;
        FrontEnd := FrontEndIn;
    end;

    procedure SetCodes(V: Integer)
    begin
        MethodCode := 'P' + Format(V);
        MethodRec."No." := V;
        Flag := true;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('pay[%1,%2,%3,%4,%5,%6,%7]', Rec.GetFilters(), MethodRec."No.", RegisterCode, MethodCode, Format(Flag, 0, 9), PLbl, PPlain));
    end;

    procedure Read(Path: Text): Text
    begin
        case Path of
            'pay.sale':
                exit(Sale.Read('sale'));
            'pay.setup':
                exit(Setup.State());
            'pay.front':
                exit(FrontEnd.State());
            else
                exit(State());
        end;
    end;
}

codeunit 88429 "CNP Sale"
{
    var
        LastEntry: Record "CKK Row";
        Rec: Record "CKK Row";
        Unit: Record "CKK Row";
        ThisSale: Codeunit "CNP Sale";
        Setup: Codeunit "CNP Setup";
        FrontEnd: Codeunit "CNP Front";
        SaleLine: Codeunit "CNP Line";
        PaymentLine: Codeunit "CNP Pay";
        IsModified: Boolean;
        Initialized: Boolean;
        Ended: Boolean;
        EndedAmount: Decimal;
        PaidAmount: Decimal;
        LastReceiptNo: Text;

    procedure InitializeAtLogin(UnitIn: Record "CKK Row"; SetupIn: Codeunit "CNP Setup")
    begin
        Unit := UnitIn;
        Setup := SetupIn;
    end;

    procedure InitializeNewSale(UnitIn: Record "CKK Row"; FrontEndIn: Codeunit "CNP Front"; SetupIn: Codeunit "CNP Setup"; ThisIn: Codeunit "CNP Sale")
    begin
        Initialized := true;
        FrontEnd := FrontEndIn;
        Unit := UnitIn;
        Setup := SetupIn;
        ThisSale := ThisIn;
        Clear(Rec);
        Rec."No." := 50;
        InitGlobalState();
        FrontEnd.StartTransaction(Rec);
    end;

    local procedure InitGlobalState()
    begin
        SaleLine.Init(Rec."No.", ThisSale, Setup, FrontEnd);
        PaymentLine.Init(Rec."No.", ThisSale, Setup, FrontEnd);
        Rec.FilterGroup(2);
        Rec.SetRange("No.", Rec."No.");
        Rec.FilterGroup(0);
    end;

    procedure GetContext(var SaleLineOut: Codeunit "CNP Line"; var PaymentLineOut: Codeunit "CNP Pay")
    begin
        SaleLineOut := SaleLine;
        PaymentLineOut := PaymentLine;
    end;

    procedure SetAmounts(V: Decimal)
    begin
        EndedAmount := V;
        PaidAmount := V / 2;
        IsModified := true;
        Ended := true;
        LastReceiptNo := 'R' + Format(V);
        LastEntry."No." := 9;
    end;

    procedure WriteTree(V: Integer)
    begin
        SetAmounts(V);
        SaleLine.SetPrice(V + 1);
        PaymentLine.SetCodes(V + 2);
        Setup.SetAll(V + 3);
        FrontEnd.SetText('t' + Format(V));
    end;

    procedure SetPayloadInteger(V: Integer)
    begin
        FrontEnd.SetPayloadInteger(V);
    end;

    procedure SetPayloadSelf()
    begin
        FrontEnd.SetPayloadSale(ThisSale);
    end;

    procedure SetPayloadSetup()
    begin
        FrontEnd.SetPayloadSetup(Setup);
    end;

    procedure State(): Text
    var
        Filters: Text;
    begin
        Rec.FilterGroup(2);
        Filters := Rec.GetFilters();
        Rec.FilterGroup(0);
        exit(StrSubstNo('sale[%1,%2,%3,%4,%5,%6,%7,', Rec."No.", Filters, Unit."No.", LastEntry."No.", Format(Initialized, 0, 9), Format(IsModified, 0, 9), Format(Ended, 0, 9))
            + StrSubstNo('%1,%2,%3]', Format(EndedAmount, 0, 9), Format(PaidAmount, 0, 9), LastReceiptNo));
    end;

    procedure Read(Path: Text): Text
    begin
        case Path of
            'sale':
                exit(State());
            'sale.this':
                exit(ThisSale.State());
            'sale.setup':
                exit(Setup.State());
            'sale.front':
                exit(FrontEnd.State());
            'sale.line':
                exit(SaleLine.State());
            'sale.pay':
                exit(PaymentLine.State());
            'line.sale', 'line.setup', 'line.front':
                exit(SaleLine.Read(Path));
            'pay.sale', 'pay.setup', 'pay.front':
                exit(PaymentLine.Read(Path));
            else
                exit('<unknown ' + Path + '>');
        end;
    end;
}

codeunit 88430 "CNP Tree Test"
{
    Subtype = Test;

    var
        POSSession: Codeunit "CNP Session";
        POSSale: Codeunit "CNP Sale";
        Initialized: Boolean;
        POSUnit: Record "CKK Row";

    local procedure StartSale()
    begin
        Initialized := true;
        POSUnit."No." := 60;
        POSSession.Constructor();
        POSSession.StartPOSSession();
        POSSession.StartTransaction();
        POSSession.GetSale(POSSale);
    end;

    local procedure ObservePaths(var Observer: Codeunit "Probe Observer"; Prefix: Text; Paths: Text)
    var
        Session: Codeunit "CNP Session";
        Path: Text;
    begin
        foreach Path in Paths.Split(',') do
            Observer.Observe(Prefix + Path, Session.Read(Path));
    end;

    local procedure AllPaths(): Text
    begin
        exit('session,sale,sale.this,sale.setup,sale.front,sale.line,sale.pay,line.sale,line.setup,line.front,pay.sale,pay.setup,pay.front,setup,front.session,front.payload');
    end;

    local procedure ObserveGlobals(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('global.initialized', Format(Initialized, 0, 9));
        Observer.Observe('global.unit', Format(POSUnit."No."));
        Observer.Observe('global.sale', POSSale.Read('sale'));
        Observer.Observe('global.sale.this', POSSale.Read('sale.this'));
        Observer.Observe('global.session', POSSession.Read('session'));
    end;

    [Test]
    procedure ClearAll_AfterWrites_ReadThroughSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartSale();
        POSSale.WriteTree(10);
        POSSale.SetPayloadInteger(5);
        Observer.Observe('before.sale', POSSale.Read('sale'));
        ClearAll();
        ObservePaths(Observer, '', AllPaths());
        Observer.Expect('before.sale', 'sale[50,No.: 50,40,9,true,true,true,10,5,R10]');
        Observer.Expect('session', 'session[40,true,1,1,session label]');
        Observer.Expect('sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('sale.this', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('sale.setup', 'setup[0,,false,false]');
        Observer.Expect('sale.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('sale.line', 'line[,0,,false,0,line label,line plain]');
        Observer.Expect('sale.pay', 'pay[,0,,,false,pay label,pay plain]');
        Observer.Expect('line.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('line.setup', 'setup[0,,false,false]');
        Observer.Expect('line.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('pay.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('pay.setup', 'setup[0,,false,false]');
        Observer.Expect('pay.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('setup', 'setup[0,,false,false]');
        Observer.Expect('front.session', 'session[40,true,1,1,session label]');
        Observer.Expect('front.payload', 'other:;kind:');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_AfterWrites_ReadThroughGlobalsAndLocalLine()
    var
        Observer: Codeunit "Probe Observer";
        POSSaleLine: Codeunit "CNP Line";
    begin
        StartSale();
        POSSale.WriteTree(11);
        POSSession.GetSaleLine(POSSaleLine);
        ClearAll();
        ObserveGlobals(Observer);
        Observer.Observe('local.line', POSSaleLine.Read('line'));
        Observer.Observe('local.line.sale', POSSaleLine.Read('line.sale'));
        Observer.Observe('local.line.setup', POSSaleLine.Read('line.setup'));
        Observer.Observe('local.line.front', POSSaleLine.Read('line.front'));
        Observer.Expect('global.initialized', 'false');
        Observer.Expect('global.unit', '0');
        Observer.Expect('global.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('global.sale.this', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('global.session', 'session[40,true,1,1,session label]');
        Observer.Expect('local.line', 'line[,0,,false,0,line label,line plain]');
        Observer.Expect('local.line.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('local.line.setup', 'setup[0,,false,false]');
        Observer.Expect('local.line.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NeverWritten_ReadThroughSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartSale();
        ClearAll();
        ObservePaths(Observer, '', AllPaths());
        Observer.Expect('session', 'session[40,true,1,1,session label]');
        Observer.Expect('sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('sale.this', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('sale.setup', 'setup[0,,false,false]');
        Observer.Expect('sale.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('sale.line', 'line[,0,,false,0,line label,line plain]');
        Observer.Expect('sale.pay', 'pay[,0,,,false,pay label,pay plain]');
        Observer.Expect('line.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('line.setup', 'setup[0,,false,false]');
        Observer.Expect('line.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('pay.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('pay.setup', 'setup[0,,false,false]');
        Observer.Expect('pay.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('setup', 'setup[0,,false,false]');
        Observer.Expect('front.session', 'session[40,true,1,1,session label]');
        Observer.Expect('front.payload', 'other:;kind:');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NeverWritten_ReadThroughGlobalsAndLocalLine()
    var
        Observer: Codeunit "Probe Observer";
        POSSaleLine: Codeunit "CNP Line";
    begin
        StartSale();
        POSSession.GetSaleLine(POSSaleLine);
        ClearAll();
        ObserveGlobals(Observer);
        Observer.Observe('local.line', POSSaleLine.Read('line'));
        Observer.Observe('local.line.sale', POSSaleLine.Read('line.sale'));
        Observer.Expect('global.initialized', 'false');
        Observer.Expect('global.unit', '0');
        Observer.Expect('global.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('global.sale.this', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('global.session', 'session[40,true,1,1,session label]');
        Observer.Expect('local.line', 'line[,0,,false,0,line label,line plain]');
        Observer.Expect('local.line.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_ThenSessionConstructor()
    var
        Observer: Codeunit "Probe Observer";
        Session: Codeunit "CNP Session";
        POSSaleLine: Codeunit "CNP Line";
    begin
        StartSale();
        POSSale.WriteTree(12);
        POSSession.GetSaleLine(POSSaleLine);
        ClearAll();
        Session.Constructor();
        ObservePaths(Observer, '', 'session,sale,sale.this,sale.setup,sale.front,sale.line,setup,front,front.session,front.payload');
        Observer.Observe('local.line', POSSaleLine.Read('line'));
        Observer.Observe('local.line.sale', POSSaleLine.Read('line.sale'));
        Observer.Observe('local.line.setup', POSSaleLine.Read('line.setup'));
        Observer.Observe('local.line.front', POSSaleLine.Read('line.front'));
        Observer.Expect('session', 'session[40,false,0,1,session label]');
        Observer.Expect('sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('sale.this', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('sale.setup', 'setup[0,,false,false]');
        Observer.Expect('sale.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('sale.line', 'line[,0,,false,0,line label,line plain]');
        Observer.Expect('setup', 'setup[31,No.: 32,true,false]');
        Observer.Expect('front', 'front[true,init;,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('front.session', 'session[40,false,0,1,session label]');
        Observer.Expect('front.payload', 'other:;kind:');
        Observer.Expect('local.line', 'line[,0,,false,0,line label,line plain]');
        Observer.Expect('local.line.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('local.line.setup', 'setup[0,,false,false]');
        Observer.Expect('local.line.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PayloadHoldsStore()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartSale();
        POSSale.WriteTree(13);
        POSSale.SetPayloadSelf();
        Observer.Observe('before.payload', POSSession.Read('front.payload'));
        ClearAll();
        ObservePaths(Observer, '', 'session,sale,sale.this,sale.setup,sale.front,line.sale,front.payload');
        Observer.Expect('before.payload', 'sale:sale[50,No.: 50,40,9,true,true,true,13,6.5,R13]');
        Observer.Expect('session', 'session[40,true,1,1,session label]');
        Observer.Expect('sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('sale.this', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('sale.setup', 'setup[0,,false,false]');
        Observer.Expect('sale.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('line.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('front.payload', 'other:;kind:');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PayloadHoldsSharedSetup()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartSale();
        POSSale.WriteTree(14);
        POSSale.SetPayloadSetup();
        Observer.Observe('before.payload', POSSession.Read('front.payload'));
        ClearAll();
        ObservePaths(Observer, '', 'sale,sale.setup,line.setup,setup,front.payload');
        Observer.Expect('before.payload', 'setup:setup[17,No.: 17,true,true]');
        Observer.Expect('sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('sale.setup', 'setup[0,,false,false]');
        Observer.Expect('line.setup', 'setup[0,,false,false]');
        Observer.Expect('setup', 'setup[0,,false,false]');
        Observer.Expect('front.payload', 'other:;kind:');
        Observer.Verify();
    end;

    [Test]
    procedure ClearSaleOnly_AfterWrites()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartSale();
        POSSale.WriteTree(15);
        Clear(POSSale);
        ObservePaths(Observer, '', AllPaths());
        Observer.Observe('global.sale', POSSale.Read('sale'));
        Observer.Observe('global.initialized', Format(Initialized, 0, 9));
        Observer.Expect('session', 'session[40,true,1,1,session label]');
        Observer.Expect('sale', 'sale[50,No.: 50,40,9,true,true,true,15,7.5,R15]');
        Observer.Expect('sale.this', 'sale[50,No.: 50,40,9,true,true,true,15,7.5,R15]');
        Observer.Expect('sale.setup', 'setup[18,No.: 18,true,true]');
        Observer.Expect('sale.front', 'front[true,init;sale50;t15;,1,t15,front label,front plain]stack[1,50,stack label,stack plain]stack[2,3,stack label,stack plain]');
        Observer.Expect('sale.line', 'line[No.: 50,7,line,true,16,line label,line plain]');
        Observer.Expect('sale.pay', 'pay[No.: 50,17,C50,P17,true,pay label,pay plain]');
        Observer.Expect('line.sale', 'sale[50,No.: 50,40,9,true,true,true,15,7.5,R15]');
        Observer.Expect('line.setup', 'setup[18,No.: 18,true,true]');
        Observer.Expect('line.front', 'front[true,init;sale50;t15;,1,t15,front label,front plain]stack[1,50,stack label,stack plain]stack[2,3,stack label,stack plain]');
        Observer.Expect('pay.sale', 'sale[50,No.: 50,40,9,true,true,true,15,7.5,R15]');
        Observer.Expect('pay.setup', 'setup[18,No.: 18,true,true]');
        Observer.Expect('pay.front', 'front[true,init;sale50;t15;,1,t15,front label,front plain]stack[1,50,stack label,stack plain]stack[2,3,stack label,stack plain]');
        Observer.Expect('setup', 'setup[18,No.: 18,true,true]');
        Observer.Expect('front.session', 'session[40,true,1,1,session label]');
        Observer.Expect('front.payload', 'other:;kind:');
        Observer.Expect('global.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('global.initialized', 'true');
        Observer.Verify();
    end;

    // ClearAll as the last statement of a test (as the point-of-sale tests end); the next test reads the session first, then
    // runs the session's Constructor. The two tests run in this order (declaration order).

    [Test]
    procedure ClearAllLast_A_WritesThenClearAll()
    begin
        StartSale();
        POSSale.WriteTree(16);
        POSSale.SetPayloadInteger(6);
        ClearAll();
    end;

    [Test]
    procedure ClearAllLast_B_NextTestReads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveGlobals(Observer);
        ObservePaths(Observer, 'next.', 'session,sale,sale.this,sale.line,line.sale,setup,front,front.payload');
        POSSession.Constructor();
        ObservePaths(Observer, 'ctor.', 'session,sale,setup,front');
        Observer.Expect('global.initialized', 'false');
        Observer.Expect('global.unit', '0');
        Observer.Expect('global.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('global.sale.this', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('global.session', 'session[40,true,1,1,session label]');
        Observer.Expect('next.session', 'session[40,true,1,1,session label]');
        Observer.Expect('next.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('next.sale.this', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('next.sale.line', 'line[,0,,false,0,line label,line plain]');
        Observer.Expect('next.line.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('next.setup', 'setup[0,,false,false]');
        Observer.Expect('next.front', 'front[false,,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Expect('next.front.payload', 'other:;kind:');
        Observer.Expect('ctor.session', 'session[40,false,0,1,session label]');
        Observer.Expect('ctor.sale', 'sale[0,,0,0,false,false,false,0,0,]');
        Observer.Expect('ctor.setup', 'setup[31,No.: 32,true,false]');
        Observer.Expect('ctor.front', 'front[true,init;,0,,front label,front plain]stack[0,0,stack label,stack plain]stack[0,0,stack label,stack plain]');
        Observer.Verify();
    end;
}
