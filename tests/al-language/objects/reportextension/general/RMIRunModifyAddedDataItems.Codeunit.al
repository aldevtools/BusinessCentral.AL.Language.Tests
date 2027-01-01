// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-run-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (69160), SH Trace 2 (53002), reportextensions "RMI Modify Zeta" (68753) and "RMI Modify Alpha" (68754)
// of RMIModifyAddedDataItems.Codeunit.al, Base Application report 302 "Get Demand To Reserve".
//
// Run() of a report variable with its request page, answered OK, next to RunModal() answered OK: the trigger trace of the data items
// that Base Application's reportextensions add to report 302, and what the variable's getters return afterwards. The trace is kept in a
// SingleInstance codeunit, so it does not depend on the report instance. See the extension file for the trace format.
codeunit 68756 "RMI Run Added DataItems"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('OkDemandRequestPage')]
    procedure Run_Ok_DemandAll()
    // CLAIM: Run() of a report variable whose request page is answered OK runs every modify() trigger on the data items that reportextensions 5932 and 929 of Base Application add to report 302, and afterwards the variable's getters return no lines.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunDemand(Observer, false, "Reservation Demand Type"::All);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforeAGR|lo.sv.AfterAGR|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|hi.asm.BeforeAGR|lo.asm.AfterAGR|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines from the variable', '0');
        Observer.Expect('sales lines from the variable', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkDemandRequestPage')]
    procedure RunModal_Ok_DemandAll()
    // CLAIM: RunModal() of the same report variable answered OK runs the same triggers in the same order, and afterwards the variable's getters return the collected lines.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunDemand(Observer, true, "Reservation Demand Type"::All);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforeAGR|lo.sv.AfterAGR|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|hi.asm.BeforeAGR|lo.asm.AfterAGR|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines from the variable', '1');
        Observer.Expect('sales lines from the variable', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkDemandRequestPage')]
    procedure Run_Ok_DemandAssemblyComponents()
    // CLAIM: Parameters set on the variable before Run() reach the run that the request page starts: with demand type Assembly Components no row trigger runs for the sales or service line.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunDemand(Observer, false, "Reservation Demand Type"::"Assembly Components");
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|hi.asm.BeforeAGR|lo.asm.AfterAGR|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines from the variable', '0');
        Observer.Expect('sales lines from the variable', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkDemandRequestPage')]
    procedure RunModal_Ok_DemandAssemblyComponents()
    // CLAIM: RunModal() with demand type Assembly Components runs the same triggers as Run() and the variable then returns the assembly line.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunDemand(Observer, true, "Reservation Demand Type"::"Assembly Components");
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|hi.asm.BeforeAGR|lo.asm.AfterAGR|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines from the variable', '1');
        Observer.Expect('sales lines from the variable', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FlagDemandRequestPage')]
    procedure Run_Ok_RequestPageFieldOfTheExtension()
    // CLAIM: A request page field of the extension that the handler sets before OK is read by every modify() trigger of that extension in a Run() of the report variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunDemand(Observer, false, "Reservation Demand Type"::All);
        Observer.Expect('log', 'lo.sol.BeforePre+flag|hi.sol.BeforePre|lo.sol.AfterPre+flag|hi.sol.AfterPre|lo.sol.BeforeAGR+flag|hi.sol.BeforeAGR|lo.sol.AfterAGR+flag|hi.sol.AfterAGR|lo.sol.BeforePost+flag|hi.sol.BeforePost|lo.sol.AfterPost+flag|hi.sol.AfterPost|lo.sv.BeforePre+flag|lo.sv.AfterPre+flag|lo.sv.BeforeAGR+flag|lo.sv.AfterAGR+flag|lo.sv.BeforePost+flag|lo.sv.AfterPost+flag|lo.asm.BeforePre+flag|hi.asm.BeforePre|lo.asm.AfterPre+flag|hi.asm.AfterPre|lo.asm.BeforeAGR+flag|hi.asm.BeforeAGR|lo.asm.AfterAGR+flag|hi.asm.AfterAGR|lo.asm.BeforePost+flag|hi.asm.BeforePost|lo.asm.AfterPost+flag|hi.asm.AfterPost');
        Observer.Expect('assembly lines from the variable', '0');
        Observer.Expect('sales lines from the variable', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FlagDemandRequestPage')]
    procedure RunModal_Ok_RequestPageFieldOfTheExtension()
    // CLAIM: The same request page field with RunModal() is read by the same triggers, and the variable then returns the collected lines.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunDemand(Observer, true, "Reservation Demand Type"::All);
        Observer.Expect('log', 'lo.sol.BeforePre+flag|hi.sol.BeforePre|lo.sol.AfterPre+flag|hi.sol.AfterPre|lo.sol.BeforeAGR+flag|hi.sol.BeforeAGR|lo.sol.AfterAGR+flag|hi.sol.AfterAGR|lo.sol.BeforePost+flag|hi.sol.BeforePost|lo.sol.AfterPost+flag|hi.sol.AfterPost|lo.sv.BeforePre+flag|lo.sv.AfterPre+flag|lo.sv.BeforeAGR+flag|lo.sv.AfterAGR+flag|lo.sv.BeforePost+flag|lo.sv.AfterPost+flag|lo.asm.BeforePre+flag|hi.asm.BeforePre|lo.asm.AfterPre+flag|hi.asm.AfterPre|lo.asm.BeforeAGR+flag|hi.asm.BeforeAGR|lo.asm.AfterAGR+flag|hi.asm.AfterAGR|lo.asm.BeforePost+flag|hi.asm.BeforePost|lo.asm.AfterPost+flag|hi.asm.AfterPost');
        Observer.Expect('assembly lines from the variable', '1');
        Observer.Expect('sales lines from the variable', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkDemandRequestPage')]
    procedure Run_Ok_ThenRunModalWithoutSetParameters()
    // CLAIM: after Run() with demand type Assembly Components, RunModal() on the same report variable with no second SetParameters call still runs with that demand type.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwice(Observer, false);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|hi.asm.BeforeAGR|lo.asm.AfterAGR|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines from the variable', '1');
        Observer.Expect('sales lines from the variable', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkDemandRequestPage')]
    procedure RunModal_Ok_ThenRunModalWithoutSetParameters()
    // CLAIM: a second RunModal() on the same report variable after a first RunModal() raises an error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunTwice(Observer, true);
        Observer.Expect('second RunModal|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('second RunModal|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('log', '');
        Observer.Expect('assembly lines from the variable', '0');
        Observer.Expect('sales lines from the variable', '0');
        Observer.Verify();
    end;

    local procedure RunDemand(var Observer: Codeunit "Probe Observer"; Modal: Boolean; DemandType: Enum "Reservation Demand Type")
    var
        Log: Codeunit "SH Trace 2";
        GetDemandToReserve: Report "Get Demand To Reserve";
        TempAssemblyLine: Record "Assembly Line" temporary;
        TempSalesLine: Record "Sales Line" temporary;
    begin
        InsertDemand();
        Log.Reset(0);
        Log.SetSeparator('|', true);

        GetDemandToReserve.SetParameters(false, DemandType, "Reservation From Stock"::" ", false);
        if Modal then
            GetDemandToReserve.RunModal()
        else
            GetDemandToReserve.Run();

        Observer.Observe('log', Log.Joined());
        GetDemandToReserve.GetAssemblyLines(TempAssemblyLine);
        GetDemandToReserve.GetSalesOrderLines(TempSalesLine);
        TempAssemblyLine.SetRange("Document No.", 'RMIASM');
        Observer.Observe('assembly lines from the variable', Format(TempAssemblyLine.Count(), 0, 9));
        TempSalesLine.SetRange("Document No.", 'RMISO');
        Observer.Observe('sales lines from the variable', Format(TempSalesLine.Count(), 0, 9));
    end;

    local procedure RunTwice(var Observer: Codeunit "Probe Observer"; FirstModal: Boolean)
    var
        Log: Codeunit "SH Trace 2";
        GetDemandToReserve: Report "Get Demand To Reserve";
        TempAssemblyLine: Record "Assembly Line" temporary;
        TempSalesLine: Record "Sales Line" temporary;
    begin
        InsertDemand();
        Log.Reset(0);
        GetDemandToReserve.SetParameters(false, "Reservation Demand Type"::"Assembly Components", "Reservation From Stock"::" ", false);
        if FirstModal then
            GetDemandToReserve.RunModal()
        else
            GetDemandToReserve.Run();

        Log.Reset(0);
        Log.SetSeparator('|', true);
        if FirstModal then begin
            asserterror GetDemandToReserve.RunModal();
            Observer.ObserveError('second RunModal');
        end else
            GetDemandToReserve.RunModal();

        Observer.Observe('log', Log.Joined());
        GetDemandToReserve.GetAssemblyLines(TempAssemblyLine);
        GetDemandToReserve.GetSalesOrderLines(TempSalesLine);
        TempAssemblyLine.SetRange("Document No.", 'RMIASM');
        Observer.Observe('assembly lines from the variable', Format(TempAssemblyLine.Count(), 0, 9));
        TempSalesLine.SetRange("Document No.", 'RMISO');
        Observer.Observe('sales lines from the variable', Format(TempSalesLine.Count(), 0, 9));
    end;

    local procedure InsertDemand()
    var
        Item: Record Item;
        AssemblyLine: Record "Assembly Line";
        SalesLine: Record "Sales Line";
        ServiceLine: Record "Service Line";
    begin
        Item.SetRange("No.", 'RMIITEM');
        Item.DeleteAll(false);
        AssemblyLine.SetRange("Document No.", 'RMIASM');
        AssemblyLine.DeleteAll(false);
        SalesLine.SetRange("Document No.", 'RMISO');
        SalesLine.DeleteAll(false);
        ServiceLine.SetRange("Document No.", 'RMISV');
        ServiceLine.DeleteAll(false);

        Item.Init();
        Item."No." := 'RMIITEM';
        Item.Type := Item.Type::Inventory;
        Item.Insert(false);

        AssemblyLine.Init();
        AssemblyLine."Document Type" := AssemblyLine."Document Type"::Order;
        AssemblyLine."Document No." := 'RMIASM';
        AssemblyLine."Line No." := 10000;
        AssemblyLine.Type := AssemblyLine.Type::Item;
        AssemblyLine."No." := 'RMIITEM';
        AssemblyLine."Remaining Quantity (Base)" := 5;
        AssemblyLine.Reserve := AssemblyLine.Reserve::Optional;
        AssemblyLine.Insert(false);

        SalesLine.Init();
        SalesLine."Document Type" := SalesLine."Document Type"::Order;
        SalesLine."Document No." := 'RMISO';
        SalesLine."Line No." := 10000;
        SalesLine.Type := SalesLine.Type::Item;
        SalesLine."No." := 'RMIITEM';
        SalesLine."Outstanding Qty. (Base)" := 5;
        SalesLine.Reserve := SalesLine.Reserve::Optional;
        SalesLine.Insert(false);

        ServiceLine.Init();
        ServiceLine."Document Type" := ServiceLine."Document Type"::Order;
        ServiceLine."Document No." := 'RMISV';
        ServiceLine."Line No." := 10000;
        ServiceLine.Type := ServiceLine.Type::Item;
        ServiceLine."No." := 'RMIITEM';
        ServiceLine."Outstanding Qty. (Base)" := 5;
        ServiceLine.Reserve := ServiceLine.Reserve::Optional;
        ServiceLine.Insert(false);
        Commit();
    end;

    [RequestPageHandler]
    procedure OkDemandRequestPage(var RequestPage: TestRequestPage "Get Demand To Reserve")
    begin
        // the request page saves its values, so the flag is set here as well
        RequestPage.RmiFlag.SetValue(false);
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure FlagDemandRequestPage(var RequestPage: TestRequestPage "Get Demand To Reserve")
    begin
        RequestPage.RmiFlag.SetValue(true);
        RequestPage.OK().Invoke();
    end;
}
