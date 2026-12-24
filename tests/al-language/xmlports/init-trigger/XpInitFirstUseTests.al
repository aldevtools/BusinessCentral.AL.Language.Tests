// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/xmlport/devenv-oninitxmlport-xmlport-trigger
// Scope: in-scope
// Fixtures used: Probe Observer, System Application codeunit "Temp Blob"; the objects of XpInitFirstUseObjects.al (this folder)
// Probe: when OnInitXmlPort of an XmlPort variable runs, and what each action of the trigger does there (al-runner issue 11596).
//   Written against a local BC 28.5 service tier as a standalone extension first; the corpus CI matrix checks BC 27.5, 28.5 and 29.0.
//   Each cell is one first use (a procedure, SetDestination, SetSource, SetTableView, a property, Export, Import, Run), one holder of the
//   variable (local, var parameter, array element, SingleInstance codeunit) or one action in the trigger. "log" holds the triggers and
//   procedures in the order they ran; [..] is a marker of the test.
// BC versions: 27, 28, 29

codeunit 60284 "XPI First Use Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XPI Log";

    local procedure Initialize()
    var
        Row: Record "XPI Row";
    begin
        Row.DeleteAll();
        Log.Arm('', 0);
    end;

    local procedure Seed()
    begin
        AddRow(1, 'a');
        AddRow(2, 'b');
    end;

    local procedure AddRow(Id: Integer; Name: Text)
    var
        Row: Record "XPI Row";
    begin
        Row.Id := Id;
        Row.Name := CopyStr(Name, 1, 30);
        Row.Insert();
    end;

    local procedure Rows(): Text
    var
        Row: Record "XPI Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + Row.Name + ',';
            until Row.Next() = 0;
        exit(Result);
    end;

    local procedure ReadAll(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Line: Text;
        Result: Text;
    begin
        if not TempBlob.HasValue() then
            exit('empty');
        TempBlob.CreateInStream(InStr);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Result += Line;
        end;
        exit(Result);
    end;

    local procedure Source(var TempBlob: Codeunit "Temp Blob"; var InStr: InStream; Content: Text)
    var
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        OutStr.WriteText(Content);
        TempBlob.CreateInStream(InStr);
    end;

    local procedure Failure(): Text
    begin
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    // One use of the variable. The step names are the names in the cells.
    local procedure Use(var Port: XmlPort "XPI Port"; Step: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Row: Record "XPI Row";
        InStr: InStream;
        OutStr: OutStream;
        Ok: Boolean;
    begin
        case Step of
            'set':
                Port.SetVal('x');
            'get':
                Port.GetVal();
            'dest':
                begin
                    TempBlob.CreateOutStream(OutStr);
                    Port.SetDestination(OutStr);
                end;
            'source':
                begin
                    Source(TempBlob, InStr, '<Root><V>in</V></Root>');
                    Port.SetSource(InStr);
                end;
            'view':
                begin
                    Row.SetRange(Id, 1);
                    Port.SetTableView(Row);
                end;
            'filename':
                Port.Filename('f.txt');
            'export':
                Port.Export();
            'exportret':
                begin
                    Ok := Port.Export();
                    Log.Add('ret ' + Format(Ok, 0, 9));
                end;
            'import':
                Port.Import();
            'importret':
                begin
                    Ok := Port.Import();
                    Log.Add('ret ' + Format(Ok, 0, 9));
                end;
        end;
    end;

    [TryFunction]
    local procedure TryUse(var Port: XmlPort "XPI Port"; Step: Text)
    begin
        Use(Port, Step);
    end;

    local procedure Outcome(var Port: XmlPort "XPI Port"; Step: Text): Text
    begin
        ClearLastError();
        if TryUse(Port, Step) then
            exit('ok');
        exit(Failure());
    end;

    // The first use of a new variable with the trigger armed once, then a procedure call and two exports to a destination each.
    local procedure FlowThenExport(What: Text; First: Text) Result: Text
    var
        Port: XmlPort "XPI Port";
    begin
        Log.Arm(What, 1);
        Result := 'first ' + Outcome(Port, First) + ' [' + Log.Take() + ']';
        Result += ' get ' + Outcome(Port, 'get') + ' [' + Log.Take() + ']';
        Result += ' export1 ' + ExportOnce(Port);
        Result += ' export2 ' + ExportOnce(Port);
    end;

    [TryFunction]
    local procedure TryExportTo(var Port: XmlPort "XPI Port"; var OutStr: OutStream)
    begin
        Port.SetDestination(OutStr);
        Port.Export();
    end;

    local procedure ExportOnce(var Port: XmlPort "XPI Port") Result: Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        ClearLastError();
        if TryExportTo(Port, OutStr) then
            Result := 'ok'
        else
            Result := Failure();
        Result += ' [' + Log.Take() + '] ' + ReadAll(TempBlob);
    end;

    [TryFunction]
    local procedure TryImportFrom(var Port: XmlPort "XPI Port"; var InStr: InStream)
    begin
        Port.SetSource(InStr);
        Port.Import();
    end;

    // The same for two imports of one row each.
    local procedure FlowThenImport(What: Text; First: Text) Result: Text
    var
        Port: XmlPort "XPI Port";
    begin
        Log.Arm(What, 1);
        Result := 'first ' + Outcome(Port, First) + ' [' + Log.Take() + ']';
        Result += ' import1 ' + ImportOnce(Port, 5);
        Result += ' import2 ' + ImportOnce(Port, 6);
        Result += ' rows ' + Rows();
    end;

    local procedure ImportOnce(var Port: XmlPort "XPI Port"; Id: Integer) Result: Text
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
    begin
        Source(TempBlob, InStr, '<Root><Row><Id>' + Format(Id) + '</Id><Name>n</Name></Row></Root>');
        ClearLastError();
        if TryImportFrom(Port, InStr) then
            Result := 'ok'
        else
            Result := Failure();
        Result += ' [' + Log.Take() + ']';
    end;

    local procedure FirstUseLog(Step: Text): Text
    var
        Port: XmlPort "XPI Port";
    begin
        Use(Port, Step);
        exit(Log.Take());
    end;

    local procedure PassOn(var Port: XmlPort "XPI Port")
    begin
        Log.Add('[passed]');
    end;

    // ----- The first use -----

    [Test]
    procedure XPI_NotUsed_NoTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
    begin
        Initialize();
        PassOn(Port);
        Clear(Port);
        Observer.Observe('log', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_FirstUse_Procedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('set', FirstUseLog('set'));
        Observer.Observe('get', FirstUseLog('get'));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_FirstUse_Stream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('dest', FirstUseLog('dest'));
        Observer.Observe('source', FirstUseLog('source'));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_FirstUse_SetTableView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('view', FirstUseLog('view'));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_FirstUse_ExportImportWithoutStream()
    var
        Observer: Codeunit "Probe Observer";
        ExportPort: XmlPort "XPI Port";
        ExportRetPort: XmlPort "XPI Port";
        ImportPort: XmlPort "XPI Port";
        ImportRetPort: XmlPort "XPI Port";
    begin
        Initialize();
        Observer.Observe('export', Outcome(ExportPort, 'export') + ' ' + Log.Take());
        Observer.Observe('exportret', Outcome(ExportRetPort, 'exportret') + ' ' + Log.Take());
        Observer.Observe('import', Outcome(ImportPort, 'import') + ' ' + Log.Take());
        Observer.Observe('importret', Outcome(ImportRetPort, 'importret') + ' ' + Log.Take());
        Observer.Verify();
    end;

    // A property of the variable, read or set, as its first use.
    [Test]
    procedure XPI_FirstUse_PropertyRead()
    var
        Observer: Codeunit "Probe Observer";
        P1: XmlPort "XPI Text Port";
        P2: XmlPort "XPI Text Port";
        P3: XmlPort "XPI Text Port";
        P4: XmlPort "XPI Text Port";
        P5: XmlPort "XPI Text Port";
        P6: XmlPort "XPI Text Port";
        P7: XmlPort "XPI Text Port";
        P8: XmlPort "XPI Text Port";
    begin
        Initialize();
        Observer.Observe('filename', P1.Filename() + ' ' + Log.Take());
        Observer.Observe('fieldseparator', P2.FieldSeparator() + ' ' + Log.Take());
        Observer.Observe('fielddelimiter', P3.FieldDelimiter() + ' ' + Log.Take());
        Observer.Observe('recordseparator', P4.RecordSeparator() + ' ' + Log.Take());
        Observer.Observe('tableseparator', P5.TableSeparator() + ' ' + Log.Take());
        Observer.Observe('textencoding', Format(P6.TextEncoding()) + ' ' + Log.Take());
        Observer.Observe('importfile', Format(P7.ImportFile(), 0, 9) + ' ' + Log.Take());
        Observer.Observe('currentpath', P8.CurrentPath() + ' ' + Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_FirstUse_PropertySet()
    var
        Observer: Codeunit "Probe Observer";
        P1: XmlPort "XPI Text Port";
        P2: XmlPort "XPI Text Port";
        P3: XmlPort "XPI Text Port";
        P4: XmlPort "XPI Text Port";
        P5: XmlPort "XPI Text Port";
        P6: XmlPort "XPI Text Port";
        P7: XmlPort "XPI Text Port";
    begin
        Initialize();
        P1.Filename('f.txt');
        Observer.Observe('filename', Log.Take() + ' ' + P1.Filename() + ' ' + Log.Take());
        P2.FieldSeparator(';');
        Observer.Observe('fieldseparator', Log.Take() + ' ' + P2.FieldSeparator() + ' ' + Log.Take());
        P3.FieldDelimiter('"');
        Observer.Observe('fielddelimiter', Log.Take() + ' ' + P3.FieldDelimiter() + ' ' + Log.Take());
        P4.RecordSeparator('!');
        Observer.Observe('recordseparator', Log.Take() + ' ' + P4.RecordSeparator() + ' ' + Log.Take());
        P5.TableSeparator('?');
        Observer.Observe('tableseparator', Log.Take() + ' ' + P5.TableSeparator() + ' ' + Log.Take());
        P6.TextEncoding(TextEncoding::UTF16);
        Observer.Observe('textencoding', Log.Take() + ' ' + Format(P6.TextEncoding()) + ' ' + Log.Take());
        P7.ImportFile(true);
        Observer.Observe('importfile', Log.Take() + ' ' + Format(P7.ImportFile(), 0, 9) + ' ' + Log.Take());
        Observer.Verify();
    end;

    // The argument is a call that logs: what runs first, the argument or the trigger.
    [Test]
    procedure XPI_FirstUse_ArgumentOrder()
    var
        Observer: Codeunit "Probe Observer";
        P1: XmlPort "XPI Port";
        P2: XmlPort "XPI Port";
    begin
        Initialize();
        P1.SetVal(Log.Mark('[arg]'));
        Observer.Observe('procedure', Log.Take());
        P2.Filename(Log.Mark('[arg]'));
        Observer.Observe('filename', Log.Take());
        Observer.Verify();
    end;

    // ----- What the caller set before the run stays -----

    [Test]
    procedure XPI_SetVal_Export()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
    begin
        Initialize();
        Seed();
        Port.SetVal('x');
        Log.Add('[set done]');
        Observer.Observe('export1', ExportOnce(Port));
        Observer.Observe('export2', ExportOnce(Port));
        Port.SetVal('y');
        Observer.Observe('export3', ExportOnce(Port));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_SetVal_Import()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
    begin
        Initialize();
        Port.SetVal('x');
        Log.Add('[set done]');
        Observer.Observe('import1', ImportOnce(Port, 5));
        Observer.Observe('import2', ImportOnce(Port, 6));
        Observer.Observe('rows', Rows());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_SetSource_ThenImport()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XPI Port";
        InStr: InStream;
    begin
        Initialize();
        Source(TempBlob, InStr, '<Root><V>in</V></Root>');
        Port.SetSource(InStr);
        Log.Add('[source done]');
        Port.Import();
        Observer.Observe('log', Log.Take());
        Observer.Verify();
    end;

    // The trigger sets a filter on the table element; the caller's view comes after it.
    [Test]
    procedure XPI_InitFilter_ThenSetTableView()
    var
        Observer: Codeunit "Probe Observer";
        FilterOnly: XmlPort "XPI Port";
        FilterThenView: XmlPort "XPI Port";
        Row: Record "XPI Row";
    begin
        Initialize();
        Seed();
        Log.Arm('filter', 1);
        Observer.Observe('init filter', ExportOnce(FilterOnly));
        Log.Arm('filter', 1);
        Row.SetRange(Id, 1);
        FilterThenView.SetTableView(Row);
        Observer.Observe('init filter, view', ExportOnce(FilterThenView));
        Observer.Verify();
    end;

    // The trigger sets the separators, the caller sets one of them after it.
    [Test]
    procedure XPI_InitSeparators_CallerWins()
    var
        Observer: Codeunit "Probe Observer";
        TempBlobInit: Codeunit "Temp Blob";
        TempBlobSet: Codeunit "Temp Blob";
        InitOnly: XmlPort "XPI Text Port";
        CallerSets: XmlPort "XPI Text Port";
        OutStr: OutStream;
    begin
        Initialize();
        Seed();
        TempBlobInit.CreateOutStream(OutStr);
        InitOnly.SetDestination(OutStr);
        InitOnly.Export();
        Observer.Observe('init only', Log.Take() + ' ' + ReadAll(TempBlobInit));
        CallerSets.FieldSeparator(';');
        CallerSets.FieldDelimiter('"');
        TempBlobSet.CreateOutStream(OutStr);
        CallerSets.SetDestination(OutStr);
        CallerSets.Export();
        Observer.Observe('caller sets', Log.Take() + ' ' + ReadAll(TempBlobSet));
        Observer.Verify();
    end;

    // ----- A new instance -----

    [Test]
    procedure XPI_Clear_NextUseRunsInitAgain()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
    begin
        Initialize();
        Port.SetVal('x');
        Clear(Port);
        Observer.Observe('until clear', Log.Take());
        Port.GetVal();
        Observer.Observe('next use', Log.Take());
        Port.GetVal();
        Observer.Observe('second use', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_StaticCalls()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        TempBlobIn: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
    begin
        Initialize();
        TempBlob.CreateOutStream(OutStr);
        Xmlport.Export(Xmlport::"XPI Port", OutStr);
        Log.Add('[exported]');
        Xmlport.Export(Xmlport::"XPI Port", OutStr);
        Observer.Observe('export', Log.Take());
        Source(TempBlobIn, InStr, '<Root><V>in</V></Root>');
        Xmlport.Import(Xmlport::"XPI Port", InStr);
        Observer.Observe('import', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_Array_EachElement()
    var
        Observer: Codeunit "Probe Observer";
        Ports: array[3] of XmlPort "XPI Port";
    begin
        Initialize();
        Ports[2].SetVal('two');
        Observer.Observe('second', Log.Take());
        Ports[1].GetVal();
        Observer.Observe('first', Log.Take());
        Ports[2].GetVal();
        Observer.Observe('second again', Log.Take());
        Clear(Ports[2]);
        Ports[2].GetVal();
        Observer.Observe('second cleared', Log.Take());
        Ports[1].GetVal();
        Observer.Observe('first again', Log.Take());
        Clear(Ports);
        Ports[1].GetVal();
        Observer.Observe('first after clear of the array', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_VarParameter_CalleeUsesFirst()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
    begin
        Initialize();
        Use(Port, 'set');
        Observer.Observe('callee', Log.Take());
        Port.GetVal();
        Observer.Observe('caller', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_LocalVariable_EachCall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('first call', FirstUseLog('set'));
        Observer.Observe('second call', FirstUseLog('get'));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_SingleInstanceHolder()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "XPI Holder";
        OtherHolder: Codeunit "XPI Holder";
    begin
        Initialize();
        Holder.Reset();
        Holder.SetVal('x');
        Observer.Observe('first use', Log.Take());
        OtherHolder.GetVal();
        Observer.Observe('other variable', Log.Take());
        Holder.Reset();
        Holder.GetVal();
        Observer.Observe('after Clear', Log.Take());
        Holder.ResetAll();
        Holder.GetVal();
        Observer.Observe('after ClearAll', Log.Take());
        Observer.Verify();
    end;

    // ----- A copy of the variable -----

    [Test]
    procedure XPI_Assign_UsedVariable()
    var
        Observer: Codeunit "Probe Observer";
        PortA: XmlPort "XPI Port";
        PortB: XmlPort "XPI Port";
    begin
        Initialize();
        PortA.SetVal('a');
        PortB := PortA;
        Observer.Observe('assigned', Log.Take());
        Observer.Observe('b', PortB.GetVal() + ' ' + Log.Take());
        PortB.SetVal('b');
        Observer.Observe('a after b set', PortA.GetVal() + ' ' + Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_Assign_UnusedVariable()
    var
        Observer: Codeunit "Probe Observer";
        PortA: XmlPort "XPI Port";
        PortB: XmlPort "XPI Port";
    begin
        Initialize();
        PortB := PortA;
        Observer.Observe('assigned', Log.Take());
        PortB.SetVal('b');
        Observer.Observe('b set', Log.Take());
        Observer.Observe('a', PortA.GetVal() + ' ' + Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_ValueParameter()
    var
        Observer: Codeunit "Probe Observer";
        Used: XmlPort "XPI Port";
        Unused: XmlPort "XPI Port";
    begin
        Initialize();
        Used.SetVal('a');
        ByValue(Used);
        Observer.Observe('used', Log.Take());
        Observer.Observe('used after', Used.GetVal() + ' ' + Log.Take());
        ByValue(Unused);
        Observer.Observe('unused', Log.Take());
        Observer.Observe('unused after', Unused.GetVal() + ' ' + Log.Take());
        Observer.Verify();
    end;

    local procedure ByValue(Port: XmlPort "XPI Port")
    begin
        Log.Add('[in]');
        Port.GetVal();
        Port.SetVal('p');
        Log.Add('[out]');
    end;

    [Test]
    procedure XPI_ReturnValue()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
    begin
        Initialize();
        Port := Make(true);
        Observer.Observe('used in the function', Log.Take());
        Observer.Observe('read', Port.GetVal() + ' ' + Log.Take());
        Port := Make(false);
        Observer.Observe('not used in the function', Log.Take());
        Observer.Observe('read again', Port.GetVal() + ' ' + Log.Take());
        Observer.Verify();
    end;

    local procedure Make(UseIt: Boolean) Port: XmlPort "XPI Port"
    begin
        if UseIt then
            Port.SetVal('m');
    end;

    [Test]
    procedure XPI_ToVariant()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
        Holder: Variant;
    begin
        Initialize();
        Holder := Port;
        Observer.Observe('assigned', Log.Take());
        Observer.Verify();
    end;

    // ----- Quit, Skip and Break in the trigger -----

    [Test]
    procedure XPI_Quit_AtFirstUse_Export()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed();
        Observer.Observe('set', FlowThenExport('quit', 'set'));
        Observer.Observe('dest', FlowThenExport('quit', 'dest'));
        Observer.Observe('view', FlowThenExport('quit', 'view'));
        Observer.Observe('filename', FlowThenExport('quit', 'filename'));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_Quit_AtFirstUse_Import()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('set', FlowThenImport('quit', 'set'));
        Observer.Observe('source', FlowThenImport('quit', 'source'));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_Quit_AtFirstUse_ReturnValue()
    var
        Observer: Codeunit "Probe Observer";
        ExportPort: XmlPort "XPI Port";
        ImportPort: XmlPort "XPI Port";
    begin
        Initialize();
        Log.Arm('quit', 1);
        Use(ExportPort, 'set');
        Observer.Observe('export', Outcome(ExportPort, 'exportret') + ' ' + Log.Take());
        Log.Arm('quit', 1);
        Use(ImportPort, 'set');
        Observer.Observe('import', Outcome(ImportPort, 'importret') + ' ' + Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_Quit_ThenClear()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
    begin
        Initialize();
        Seed();
        Log.Arm('quit', 1);
        Use(Port, 'set');
        Clear(Port);
        Observer.Observe('export', ExportOnce(Port));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_SkipBreak_AtFirstUse_Export()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed();
        Observer.Observe('skip', FlowThenExport('skip', 'set'));
        Observer.Observe('break', FlowThenExport('break', 'set'));
        Observer.Observe('unbound', FlowThenExport('unbound', 'set'));
        Observer.Observe('skip dest', FlowThenExport('skip', 'dest'));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_SkipBreak_AtFirstUse_Import()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('skip', FlowThenImport('skip', 'set'));
        Initialize();
        Observer.Observe('break', FlowThenImport('break', 'source'));
        Initialize();
        Observer.Observe('unbound', FlowThenImport('unbound', 'set'));
        Observer.Verify();
    end;

    // ----- An error in the trigger -----

    [Test]
    procedure XPI_Error_AtFirstUse_TryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed();
        Observer.Observe('set', FlowThenExport('error', 'set'));
        Observer.Observe('dest', FlowThenExport('error', 'dest'));
        Observer.Observe('view', FlowThenExport('error', 'view'));
        Observer.Observe('filename', FlowThenExport('error', 'filename'));
        Observer.Observe('export', FlowThenExport('error', 'export'));
        Observer.Observe('exportret', FlowThenExport('error', 'exportret'));
        Observer.Observe('importret', FlowThenImport('error', 'importret'));
        Observer.Verify();
    end;

    [Test]
    procedure XPI_Error_Twice()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
    begin
        Initialize();
        Log.Arm('error', 2);
        Observer.Observe('first', Outcome(Port, 'set') + ' ' + Log.Take());
        Observer.Observe('second', Outcome(Port, 'set') + ' ' + Log.Take());
        Observer.Observe('third', Outcome(Port, 'get') + ' ' + Log.Take());
        Observer.Observe('fourth', Outcome(Port, 'get') + ' ' + Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_Error_AtFirstUse_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
    begin
        Initialize();
        Log.Arm('error', 1);
        asserterror Port.SetVal('x');
        Observer.Observe('first', Failure() + ' ' + Log.Take());
        Port.GetVal();
        Observer.Observe('next', Log.Take());
        Port.GetVal();
        Observer.Observe('later', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_Error_AtFirstUse_CodeunitRun()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "XPI Holder";
        Ok: Boolean;
    begin
        Initialize();
        Commit();
        Holder.Reset();
        Log.Arm('error', 1);
        Ok := Codeunit.Run(Codeunit::"XPI Run Holder");
        Observer.Observe('first', Format(Ok, 0, 9) + ' ' + Failure() + ' ' + Log.Take());
        Ok := Codeunit.Run(Codeunit::"XPI Run Holder");
        Observer.Observe('next', Format(Ok, 0, 9) + ' ' + Log.Take());
        Holder.GetVal();
        Observer.Observe('later', Log.Take());
        Holder.Reset();
        Observer.Verify();
    end;

    // The trigger writes a row: it is there after the first use, and gone after an error caught by asserterror.
    [Test]
    procedure XPI_InitWritesRow()
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPI Port";
        FailPort: XmlPort "XPI Port";
        Row: Record "XPI Row";
    begin
        Initialize();
        Log.Arm('insert', 1);
        Port.SetVal('x');
        Observer.Observe('insert', Rows() + ' ' + Log.Take());
        Row.DeleteAll();
        Commit();
        Log.Arm('inserterror', 1);
        asserterror FailPort.SetVal('x');
        Observer.Observe('insert and error', Rows() + ' ' + Failure() + ' ' + Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure XPI_StaticExportImport_ErrorAndQuit_ReturnValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Commit();
        Observer.Observe('export error', StaticOutcome('error', true));
        Observer.Observe('import error', StaticOutcome('error', false));
        Observer.Observe('export quit', StaticOutcome('quit', true));
        Observer.Observe('import quit', StaticOutcome('quit', false));
        Observer.Verify();
    end;

    // A guarded static Import after a write that is not committed, for a port with OnInitXmlPort.
    [Test]
    procedure XPI_StaticImport_AfterWrite_ReturnValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AddRow(1, 'a');
        Observer.Observe('import', StaticOutcome('', false));
        Observer.Verify();
    end;

    local procedure StaticOutcome(What: Text; IsExport: Boolean): Text
    begin
        Log.Arm(What, 1);
        ClearLastError();
        if TryStatic(IsExport) then
            exit('ok ' + Log.Take());
        exit(Failure() + ' ' + Log.Take());
    end;

    [TryFunction]
    local procedure TryStatic(IsExport: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        OutStr: OutStream;
        Ok: Boolean;
    begin
        if IsExport then begin
            TempBlob.CreateOutStream(OutStr);
            Ok := Xmlport.Export(Xmlport::"XPI Port", OutStr);
        end else begin
            Source(TempBlob, InStr, '<Root><V>in</V></Root>');
            Ok := Xmlport.Import(Xmlport::"XPI Port", InStr);
        end;
        Log.Add('ret ' + Format(Ok, 0, 9));
    end;

    // ----- Run() of a port with a request page (no handler can take it) -----

    [Test]
    procedure XPI_Run_RequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Commit();
        Observer.Observe('run', RunPage('', false));
        Observer.Observe('set, run', RunPage('', true));
        Observer.Observe('quit, run', RunPage('quit', false));
        Observer.Observe('quit, set, run', RunPage('quit', true));
        Observer.Observe('skip, run', RunPage('skip', false));
        Observer.Observe('break, run', RunPage('break', false));
        Observer.Observe('unbound, run', RunPage('unbound', false));
        Observer.Observe('error, run', RunPage('error', false));
        Observer.Verify();
    end;

    local procedure RunPage(What: Text; SetFirst: Boolean): Text
    var
        Port: XmlPort "XPI Page Port";
    begin
        Log.Arm(What, 1);
        ClearLastError();
        if TryRunPage(Port, SetFirst) then
            exit('ok ' + Log.Take());
        exit(Failure() + ' ' + Log.Take());
    end;

    [TryFunction]
    local procedure TryRunPage(var Port: XmlPort "XPI Page Port"; SetFirst: Boolean)
    begin
        if SetFirst then
            Port.SetVal('x');
        Port.Run();
    end;
}
