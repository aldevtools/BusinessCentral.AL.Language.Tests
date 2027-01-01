// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (69160), SH Trace 2 (53002), Base Application reports 302 "Get Demand To Reserve" and 35
// "Document Entries" with the reportextensions Base Application ships for them.
//
// What a reportextension of a partner app does with a data item that a reportextension shipped inside Base Application adds:
//   * report 302: the two extensions below modify() the report's own data item SalesOrderLine, the data item ServiceOrderLine that
//     reportextension 5932 adds, and the data item AssemblyLine that reportextension 929 adds. The one with the lower object id has
//     the name that sorts last. Each trigger appends "<extension>.<item>.<trigger>" to the trace (lo = lower object id,
//     hi = higher; sol = SalesOrderLine, sv = ServiceOrderLine, asm = AssemblyLine; "+flag" = the request page field of the
//     lower extension is set). The row triggers log only this codeunit's own documents, the demo company holds other rows.
//     The higher-id extension is declared first in this file, so declaration order, name order and id order can be told apart.
//     The trace mode (values of this codeunit only) selects what a trigger does besides logging: 6875201 writes the row;
//     6875202 and 6875203: the lower extension calls CurrReport.Break() in OnBeforePreDataItem or OnAfterPreDataItem;
//     6875204 and 6875205: it calls CurrReport.Skip() in OnBeforeAfterGetRecord or OnAfterAfterGetRecord.
//   * report 35: the third extension adds a column to "Service Ledger Entry" (added by reportextension 6465) and to
//     "Capacity Ledger Entry" (added by reportextension 99000965). The dataset is read from SaveAs with ReportFormat::Xml.
// RunModal (not Run) on report 302: Run frees the report instance, so the getters would read an unrun one.
codeunit 68752 "RMI Modify Added DataItems"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    [HandlerFunctions('OkGetDemandToReserve')]
    procedure ModifyAddedDataItem_DemandAll_EveryTriggerKindRunsThroughBothExtensionsInObjectIdOrder()
    // CLAIM: modify() triggers of two reportextensions of one app run kind by kind, per kind through both extensions in object id order (not name order, not declaration order) where both modify the item; the items run SalesOrderLine, ServiceOrderLine (added by Base Application's reportextension 5932), AssemblyLine (added by Base Application's reportextension 929).
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::All, 5, 0);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforeAGR|lo.sv.AfterAGR|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|hi.asm.BeforeAGR|lo.asm.AfterAGR|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '1');
        Observer.Expect('assembly line Remaining Quantity (Base)', '5');
        Observer.Expect('sales lines collected', '1');
        Observer.Expect('sales line Outstanding Qty. (Base)', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkGetDemandToReserve')]
    procedure ModifyAddedDataItem_DemandSalesOrders_ServiceAndAssemblyItemsBreakButTheirPrePostTriggersRun()
    // CLAIM: When ServiceOrderLine (added by Base Application's reportextension 5932) and AssemblyLine (added by Base Application's reportextension 929) break in their own OnPreDataItem (demand type Sales Orders), their Pre and Post modify triggers still run and no row trigger runs for the test's own line.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::"Sales Orders", 5, 0);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '0');
        Observer.Expect('assembly line Remaining Quantity (Base)', 'none');
        Observer.Expect('sales lines collected', '1');
        Observer.Expect('sales line Outstanding Qty. (Base)', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkGetDemandToReserve')]
    procedure ModifyAddedDataItem_DemandAssemblyComponents_SalesAndServiceItemsBreakButTheirPrePostTriggersRun()
    // CLAIM: When SalesOrderLine and ServiceOrderLine (added by Base Application's reportextension 5932) break in their own OnPreDataItem (demand type Assembly Components), their Pre and Post modify triggers still run and no row trigger runs for the test's own line.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::"Assembly Components", 5, 0);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|hi.asm.BeforeAGR|lo.asm.AfterAGR|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '1');
        Observer.Expect('assembly line Remaining Quantity (Base)', '5');
        Observer.Expect('sales lines collected', '0');
        Observer.Expect('sales line Outstanding Qty. (Base)', 'none');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkGetDemandToReserve')]
    procedure ModifyAddedDataItem_ZeroRemainingQuantity_NoRowTriggerForTheLineButPreAndPostTriggersRun()
    // CLAIM: When the view of the added data item AssemblyLine (added by Base Application's reportextension 929) excludes the row, its Pre and Post modify triggers run and no row trigger runs for the test's own line.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::All, 0, 0);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforeAGR|lo.sv.AfterAGR|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '0');
        Observer.Expect('assembly line Remaining Quantity (Base)', 'none');
        Observer.Expect('sales lines collected', '1');
        Observer.Expect('sales line Outstanding Qty. (Base)', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkGetDemandToReserve')]
    procedure ModifyAddedDataItem_BreakInOnBeforePreDataItem_TheTestLineIsNotReadAndLaterTriggersStillRun()
    // CLAIM: CurrReport.Break() in the lower-id extension's OnBeforePreDataItem of AssemblyLine (added by Base Application's reportextension 929) keeps the test's own line from being read; the higher-id extension's triggers, OnAfterPreDataItem and the Post triggers still run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::All, 5, 6875202);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforeAGR|lo.sv.AfterAGR|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '0');
        Observer.Expect('assembly line Remaining Quantity (Base)', 'none');
        Observer.Expect('sales lines collected', '1');
        Observer.Expect('sales line Outstanding Qty. (Base)', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkGetDemandToReserve')]
    procedure ModifyAddedDataItem_BreakInOnAfterPreDataItem_TheTestLineIsNotReadAndLaterTriggersStillRun()
    // CLAIM: CurrReport.Break() in the lower-id extension's OnAfterPreDataItem of AssemblyLine (added by Base Application's reportextension 929) keeps the test's own line from being read; the higher-id extension's triggers and the Post triggers still run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::All, 5, 6875203);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforeAGR|lo.sv.AfterAGR|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '0');
        Observer.Expect('assembly line Remaining Quantity (Base)', 'none');
        Observer.Expect('sales lines collected', '1');
        Observer.Expect('sales line Outstanding Qty. (Base)', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkGetDemandToReserve')]
    procedure ModifyAddedDataItem_SkipInOnBeforeAfterGetRecord_DoesNotStopTheRowOrTheOtherTriggers()
    // CLAIM: CurrReport.Skip() in the lower-id extension's OnBeforeAfterGetRecord of AssemblyLine (added by Base Application's reportextension 929) does not skip the row: the row is collected and the remaining triggers run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::All, 5, 6875204);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforeAGR|lo.sv.AfterAGR|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|lo.asm.SkipBefore|hi.asm.BeforeAGR|lo.asm.AfterAGR|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '1');
        Observer.Expect('assembly line Remaining Quantity (Base)', '5');
        Observer.Expect('sales lines collected', '1');
        Observer.Expect('sales line Outstanding Qty. (Base)', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkGetDemandToReserve')]
    procedure ModifyAddedDataItem_SkipInOnAfterAfterGetRecord_DoesNotStopTheOtherTriggers()
    // CLAIM: CurrReport.Skip() in the lower-id extension's OnAfterAfterGetRecord of AssemblyLine (added by Base Application's reportextension 929) does not stop the remaining triggers.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::All, 5, 6875205);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforeAGR|lo.sv.AfterAGR|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|hi.asm.BeforeAGR|lo.asm.AfterAGR|lo.asm.SkipAfter|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '1');
        Observer.Expect('assembly line Remaining Quantity (Base)', '5');
        Observer.Expect('sales lines collected', '1');
        Observer.Expect('sales line Outstanding Qty. (Base)', '5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkGetDemandToReserve')]
    procedure ModifyAddedDataItem_RowWrittenInTheTriggers_OwnTriggerSeesTheOnBeforeWriteNotTheOnAfterWrite()
    // CLAIM: A field written in OnBeforeAfterGetRecord (the last writer wins) reaches the row the data item's own trigger collects on SalesOrderLine and AssemblyLine (added by Base Application's reportextension 929); a write in OnAfterAfterGetRecord does not.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::All, 5, 6875201);
        Observer.Expect('log', 'lo.sol.BeforePre|hi.sol.BeforePre|lo.sol.AfterPre|hi.sol.AfterPre|lo.sol.BeforeAGR|hi.sol.BeforeAGR|lo.sol.AfterAGR|hi.sol.AfterAGR|lo.sol.BeforePost|hi.sol.BeforePost|lo.sol.AfterPost|hi.sol.AfterPost|lo.sv.BeforePre|lo.sv.AfterPre|lo.sv.BeforeAGR|lo.sv.AfterAGR|lo.sv.BeforePost|lo.sv.AfterPost|lo.asm.BeforePre|hi.asm.BeforePre|lo.asm.AfterPre|hi.asm.AfterPre|lo.asm.BeforeAGR|hi.asm.BeforeAGR|lo.asm.AfterAGR|hi.asm.AfterAGR|lo.asm.BeforePost|hi.asm.BeforePost|lo.asm.AfterPost|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '1');
        Observer.Expect('assembly line Remaining Quantity (Base)', '12');
        Observer.Expect('sales lines collected', '1');
        Observer.Expect('sales line Outstanding Qty. (Base)', '14');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FlagGetDemandToReserve')]
    procedure ModifyAddedDataItem_RequestPageFieldOfTheExtension_TriggersReadTheValueSetInTheHandler()
    // CLAIM: Every modify() trigger of an extension reads the value its request page field got in the request page handler.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunModifiedDemand(Observer, "Reservation Demand Type"::All, 5, 0);
        Observer.Expect('log', 'lo.sol.BeforePre+flag|hi.sol.BeforePre|lo.sol.AfterPre+flag|hi.sol.AfterPre|lo.sol.BeforeAGR+flag|hi.sol.BeforeAGR|lo.sol.AfterAGR+flag|hi.sol.AfterAGR|lo.sol.BeforePost+flag|hi.sol.BeforePost|lo.sol.AfterPost+flag|hi.sol.AfterPost|lo.sv.BeforePre+flag|lo.sv.AfterPre+flag|lo.sv.BeforeAGR+flag|lo.sv.AfterAGR+flag|lo.sv.BeforePost+flag|lo.sv.AfterPost+flag|lo.asm.BeforePre+flag|hi.asm.BeforePre|lo.asm.AfterPre+flag|hi.asm.AfterPre|lo.asm.BeforeAGR+flag|hi.asm.BeforeAGR|lo.asm.AfterAGR+flag|hi.asm.AfterAGR|lo.asm.BeforePost+flag|hi.asm.BeforePost|lo.asm.AfterPost+flag|hi.asm.AfterPost');
        Observer.Expect('assembly lines collected', '1');
        Observer.Expect('assembly line Remaining Quantity (Base)', '5');
        Observer.Expect('sales lines collected', '1');
        Observer.Expect('sales line Outstanding Qty. (Base)', '5');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnOnAddedDataItem_ServiceLedgerEntry_DatasetHoldsOneValuePerRow()
    // CLAIM: A column a reportextension adds to the data item "Service Ledger Entry", which Base Application's reportextension 6465 adds to report 35, is in the dataset with the value of each row the item reads.
    var
        Observer: Codeunit "Probe Observer";
        ServiceLedgerEntry: Record "Service Ledger Entry";
        EntryNo: Integer;
    begin
        Initialize();
        for EntryNo := 900000001 to 900000002 do begin
            ServiceLedgerEntry.Init();
            ServiceLedgerEntry."Entry No." := EntryNo;
            ServiceLedgerEntry."Document No." := 'RMIDOC';
            ServiceLedgerEntry.Insert(false);
        end;
        Commit();

        ObserveDocumentEntriesColumn(Observer, Database::"Service Ledger Entry", 'RmiServRow');

        Observer.Expect('values', 'RMIDOC:900000001|RMIDOC:900000002|');
        Observer.Verify();
    end;

    [Test]
    procedure ColumnOnAddedDataItem_CapacityLedgerEntry_DatasetHoldsOneValuePerRow()
    // CLAIM: A column a reportextension adds to the data item "Capacity Ledger Entry", which Base Application's reportextension 99000965 adds to report 35, is in the dataset with the value of each row the item reads.
    var
        Observer: Codeunit "Probe Observer";
        CapacityLedgerEntry: Record "Capacity Ledger Entry";
        EntryNo: Integer;
    begin
        Initialize();
        for EntryNo := 900000001 to 900000002 do begin
            CapacityLedgerEntry.Init();
            CapacityLedgerEntry."Entry No." := EntryNo;
            CapacityLedgerEntry."Document No." := 'RMIDOC';
            CapacityLedgerEntry.Insert(false);
        end;
        Commit();

        ObserveDocumentEntriesColumn(Observer, Database::"Capacity Ledger Entry", 'RmiCapRow');

        Observer.Expect('values', 'RMIDOC:900000001|RMIDOC:900000002|');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Item: Record Item;
        AssemblyLine: Record "Assembly Line";
        SalesLine: Record "Sales Line";
        ServiceLine: Record "Service Line";
        ServiceLedgerEntry: Record "Service Ledger Entry";
        CapacityLedgerEntry: Record "Capacity Ledger Entry";
        Log: Codeunit "SH Trace 2";
    begin
        Item.SetRange("No.", 'RMIITEM');
        Item.DeleteAll(false);
        AssemblyLine.SetRange("Document No.", 'RMIASM');
        AssemblyLine.DeleteAll(false);
        SalesLine.SetRange("Document No.", 'RMISO');
        SalesLine.DeleteAll(false);
        ServiceLine.SetRange("Document No.", 'RMISV');
        ServiceLine.DeleteAll(false);
        ServiceLedgerEntry.SetRange("Document No.", 'RMIDOC');
        ServiceLedgerEntry.DeleteAll(false);
        CapacityLedgerEntry.SetRange("Document No.", 'RMIDOC');
        CapacityLedgerEntry.DeleteAll(false);
        Log.Reset(0);
        Log.SetSeparator('|', true);
    end;

    local procedure InsertDemand(AssemblyRemainingQtyBase: Decimal)
    var
        Item: Record Item;
        AssemblyLine: Record "Assembly Line";
        SalesLine: Record "Sales Line";
        ServiceLine: Record "Service Line";
    begin
        Item."No." := 'RMIITEM';
        Item.Type := Item.Type::Inventory;
        Item.Insert(false);

        AssemblyLine."Document Type" := AssemblyLine."Document Type"::Order;
        AssemblyLine."Document No." := 'RMIASM';
        AssemblyLine."Line No." := 10000;
        AssemblyLine.Type := AssemblyLine.Type::Item;
        AssemblyLine."No." := Item."No.";
        AssemblyLine."Remaining Quantity (Base)" := AssemblyRemainingQtyBase;
        AssemblyLine.Reserve := AssemblyLine.Reserve::Optional;
        AssemblyLine.Insert(false);

        SalesLine."Document Type" := SalesLine."Document Type"::Order;
        SalesLine."Document No." := 'RMISO';
        SalesLine."Line No." := 10000;
        SalesLine.Type := SalesLine.Type::Item;
        SalesLine."No." := Item."No.";
        SalesLine."Outstanding Qty. (Base)" := 5;
        SalesLine.Reserve := SalesLine.Reserve::Optional;
        SalesLine.Insert(false);

        ServiceLine."Document Type" := ServiceLine."Document Type"::Order;
        ServiceLine."Document No." := 'RMISV';
        ServiceLine."Line No." := 10000;
        ServiceLine.Type := ServiceLine.Type::Item;
        ServiceLine."No." := Item."No.";
        ServiceLine."Outstanding Qty. (Base)" := 5;
        ServiceLine.Reserve := ServiceLine.Reserve::Optional;
        ServiceLine.Insert(false);
        Commit();
    end;

    local procedure RunModifiedDemand(var Observer: Codeunit "Probe Observer"; DemandType: Enum "Reservation Demand Type"; AssemblyRemainingQtyBase: Decimal; TraceMode: Integer)
    var
        Log: Codeunit "SH Trace 2";
        GetDemandToReserve: Report "Get Demand To Reserve";
        TempAssemblyLine: Record "Assembly Line" temporary;
        TempSalesLine: Record "Sales Line" temporary;
    begin
        InsertDemand(AssemblyRemainingQtyBase);

        Log.SetMode(TraceMode);
        GetDemandToReserve.SetParameters(false, DemandType, "Reservation From Stock"::" ", false);
        GetDemandToReserve.RunModal();
        Log.SetMode(0);
        GetDemandToReserve.GetAssemblyLines(TempAssemblyLine);
        GetDemandToReserve.GetSalesOrderLines(TempSalesLine);

        Observer.Observe('log', Log.Joined());
        TempAssemblyLine.SetRange("Document No.", 'RMIASM');
        Observer.Observe('assembly lines collected', Format(TempAssemblyLine.Count(), 0, 9));
        if TempAssemblyLine.FindFirst() then
            Observer.Observe('assembly line Remaining Quantity (Base)', Format(TempAssemblyLine."Remaining Quantity (Base)", 0, 9))
        else
            Observer.Observe('assembly line Remaining Quantity (Base)', 'none');
        TempSalesLine.SetRange("Document No.", 'RMISO');
        Observer.Observe('sales lines collected', Format(TempSalesLine.Count(), 0, 9));
        if TempSalesLine.FindFirst() then
            Observer.Observe('sales line Outstanding Qty. (Base)', Format(TempSalesLine."Outstanding Qty. (Base)", 0, 9))
        else
            Observer.Observe('sales line Outstanding Qty. (Base)', 'none');
    end;

    // Runs report 35 for one document entry of the table and observes the values of one dataset column, in dataset order.
    local procedure ObserveDocumentEntriesColumn(var Observer: Codeunit "Probe Observer"; TableId: Integer; ColumnName: Text)
    var
        TempDocumentEntry: Record "Document Entry" temporary;
        TempBlob: Codeunit "Temp Blob";
        DocumentEntries: Report "Document Entries";
        Dataset: XmlDocument;
        Nodes: XmlNodeList;
        Node: XmlNode;
        OutStr: OutStream;
        InStr: InStream;
        Values: Text;
    begin
        TempDocumentEntry."Entry No." := 1;
        TempDocumentEntry."Table ID" := TableId;
        TempDocumentEntry."No. of Records" := 2;
        TempDocumentEntry.Insert();
        DocumentEntries.TransferDocEntries(TempDocumentEntry);
        DocumentEntries.TransferFilters('RMIDOC', '');
        TempBlob.CreateOutStream(OutStr);
        DocumentEntries.SaveAs('', ReportFormat::Xml, OutStr);
        TempBlob.CreateInStream(InStr);
        XmlDocument.ReadFrom(InStr, Dataset);
        Dataset.SelectNodes('//Column[@name=''' + ColumnName + ''']', Nodes);
        foreach Node in Nodes do
            Values += Node.AsXmlElement().InnerText() + '|';
        Observer.Observe('values', Values);
    end;

    [RequestPageHandler]
    procedure OkGetDemandToReserve(var RequestPage: TestRequestPage "Get Demand To Reserve")
    begin
        // the request page saves its values, so the flag is set here as well
        RequestPage.RmiFlag.SetValue(false);
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure FlagGetDemandToReserve(var RequestPage: TestRequestPage "Get Demand To Reserve")
    begin
        RequestPage.RmiFlag.SetValue(true);
        RequestPage.OK().Invoke();
    end;
}

// local object: its own modify() of the data items a Base Application reportextension adds to report 302 is under test
reportextension 68754 "RMI Modify Alpha" extends "Get Demand To Reserve"
{
    dataset
    {
        modify(SalesOrderLine)
        {
            trigger OnBeforePreDataItem()
            begin
                Trace('sol', 'BeforePre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Trace('sol', 'AfterPre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                if SalesOrderLine."Document No." = 'RMISO' then begin
                    Trace('sol', 'BeforeAGR');
                    if Log.Mode() = 6875201 then
                        SalesOrderLine."Outstanding Qty. (Base)" := 14;
                end;
            end;

            trigger OnAfterAfterGetRecord()
            begin
                if SalesOrderLine."Document No." = 'RMISO' then begin
                    Trace('sol', 'AfterAGR');
                    if Log.Mode() = 6875201 then
                        SalesOrderLine."Outstanding Qty. (Base)" := 24;
                end;
            end;

            trigger OnBeforePostDataItem()
            begin
                Trace('sol', 'BeforePost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Trace('sol', 'AfterPost');
            end;
        }
        modify(AssemblyLine)
        {
            trigger OnBeforePreDataItem()
            begin
                Trace('asm', 'BeforePre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Trace('asm', 'AfterPre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                if AssemblyLine."Document No." = 'RMIASM' then begin
                    Trace('asm', 'BeforeAGR');
                    if Log.Mode() = 6875201 then
                        AssemblyLine."Remaining Quantity (Base)" := 12;
                end;
            end;

            trigger OnAfterAfterGetRecord()
            begin
                if AssemblyLine."Document No." = 'RMIASM' then begin
                    Trace('asm', 'AfterAGR');
                    if Log.Mode() = 6875201 then
                        AssemblyLine."Remaining Quantity (Base)" := 22;
                end;
            end;

            trigger OnBeforePostDataItem()
            begin
                Trace('asm', 'BeforePost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Trace('asm', 'AfterPost');
            end;
        }
    }

    var
        Log: Codeunit "SH Trace 2";

    local procedure Trace(Item: Text; Kind: Text)
    begin
        Log.Add('hi.' + Item + '.' + Kind);
    end;
}

// local object: its own modify() of the data items a Base Application reportextension adds to report 302 is under test
reportextension 68753 "RMI Modify Zeta" extends "Get Demand To Reserve"
{
    dataset
    {
        modify(SalesOrderLine)
        {
            trigger OnBeforePreDataItem()
            begin
                Trace('sol', 'BeforePre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Trace('sol', 'AfterPre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                if SalesOrderLine."Document No." = 'RMISO' then begin
                    Trace('sol', 'BeforeAGR');
                    if Log.Mode() = 6875201 then
                        SalesOrderLine."Outstanding Qty. (Base)" := 13;
                end;
            end;

            trigger OnAfterAfterGetRecord()
            begin
                if SalesOrderLine."Document No." = 'RMISO' then begin
                    Trace('sol', 'AfterAGR');
                    if Log.Mode() = 6875201 then
                        SalesOrderLine."Outstanding Qty. (Base)" := 23;
                end;
            end;

            trigger OnBeforePostDataItem()
            begin
                Trace('sol', 'BeforePost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Trace('sol', 'AfterPost');
            end;
        }
        modify(ServiceOrderLine)
        {
            trigger OnBeforePreDataItem()
            begin
                Trace('sv', 'BeforePre');
            end;

            trigger OnAfterPreDataItem()
            begin
                Trace('sv', 'AfterPre');
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                if ServiceOrderLine."Document No." = 'RMISV' then
                    Trace('sv', 'BeforeAGR');
            end;

            trigger OnAfterAfterGetRecord()
            begin
                if ServiceOrderLine."Document No." = 'RMISV' then
                    Trace('sv', 'AfterAGR');
            end;

            trigger OnBeforePostDataItem()
            begin
                Trace('sv', 'BeforePost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Trace('sv', 'AfterPost');
            end;
        }
        modify(AssemblyLine)
        {
            trigger OnBeforePreDataItem()
            begin
                Trace('asm', 'BeforePre');
                if Log.Mode() = 6875202 then
                    CurrReport.Break();
            end;

            trigger OnAfterPreDataItem()
            begin
                Trace('asm', 'AfterPre');
                if Log.Mode() = 6875203 then
                    CurrReport.Break();
            end;

            trigger OnBeforeAfterGetRecord()
            begin
                if AssemblyLine."Document No." = 'RMIASM' then begin
                    Trace('asm', 'BeforeAGR');
                    if Log.Mode() = 6875201 then
                        AssemblyLine."Remaining Quantity (Base)" := 11;
                    if Log.Mode() = 6875204 then begin
                        Trace('asm', 'SkipBefore');
                        CurrReport.Skip();
                    end;
                end;
            end;

            trigger OnAfterAfterGetRecord()
            begin
                if AssemblyLine."Document No." = 'RMIASM' then begin
                    Trace('asm', 'AfterAGR');
                    if Log.Mode() = 6875201 then
                        AssemblyLine."Remaining Quantity (Base)" := 21;
                    if Log.Mode() = 6875205 then begin
                        Trace('asm', 'SkipAfter');
                        CurrReport.Skip();
                    end;
                end;
            end;

            trigger OnBeforePostDataItem()
            begin
                Trace('asm', 'BeforePost');
            end;

            trigger OnAfterPostDataItem()
            begin
                Trace('asm', 'AfterPost');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(RmiFlag; RmiFlag)
                {
                    ApplicationArea = All;
                    Caption = 'Rmi flag';
                    ToolTip = 'Read by the triggers of this extension.';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace 2";
        RmiFlag: Boolean;

    local procedure Trace(Item: Text; Kind: Text)
    begin
        if RmiFlag then
            Log.Add('lo.' + Item + '.' + Kind + '+flag')
        else
            Log.Add('lo.' + Item + '.' + Kind);
    end;
}

// local object: its own columns on data items that Base Application reportextensions add to report 35 are under test
reportextension 68755 "RMI Entry Columns" extends "Document Entries"
{
    dataset
    {
        add("Service Ledger Entry")
        {
            column(RmiServRow; "Document No." + ':' + Format("Entry No.", 0, 9))
            {
            }
        }
        add("Capacity Ledger Entry")
        {
            column(RmiCapRow; "Document No." + ':' + Format("Entry No.", 0, 9))
            {
            }
        }
    }
}
