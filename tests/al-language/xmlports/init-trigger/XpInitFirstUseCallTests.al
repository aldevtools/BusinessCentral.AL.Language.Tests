// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/xmlport/devenv-oninitxmlport-xmlport-trigger
// Scope: in-scope
// Fixtures used: Probe Observer, System Application codeunit "Temp Blob"; the objects of XpInitFirstUseObjects.al (this folder)
// Probe: OnInitXmlPort of an XmlPort variable at more kinds of first use (al-runner issue 11596): a TryFunction of the port, a returned
//   variable as argument, an Import of an export-only port, a static Export with a record, a static Import after an uncommitted write,
//   and the TextEncoding of an export set by the trigger and by the caller.
//   "log" holds the triggers and procedures in the order they ran; [..] is a marker of the test.
// BC versions: 27, 28, 29

xmlport 60004 "XPI Try Port"
{
    Direction = Both;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }

    trigger OnInitXmlPort()
    var
        What: Text;
    begin
        What := Log.NextAction();
        Log.Add('init' + What);
        if What = ' error' then
            Error('init failed');
    end;

    var
        Log: Codeunit "XPI Log";

    [TryFunction]
    procedure TryPlain()
    begin
        Log.Add('plain');
    end;

    [TryFunction]
    procedure TryArg(NewVal: Text)
    begin
        Log.Add('arg ' + NewVal);
    end;

    [TryFunction]
    procedure TryFail()
    begin
        Log.Add('fail');
        Error('procedure failed');
    end;
}

xmlport 60005 "XPI Export Only Port"
{
    Direction = Export;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }

    trigger OnInitXmlPort()
    var
        What: Text;
    begin
        What := Log.NextAction();
        Log.Add('init' + What);
        case What of
            ' quit':
                currXMLport.Quit();
            ' error':
                Error('init failed');
        end;
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "XPI Log";
}

xmlport 60006 "XPI Import Only Port"
{
    Direction = Import;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }

    trigger OnInitXmlPort()
    var
        What: Text;
    begin
        What := Log.NextAction();
        Log.Add('init' + What);
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "XPI Log";
}

xmlport 60007 "XPI Export Only Plain"
{
    Direction = Export;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }
}

xmlport 60008 "XPI Import Only Plain"
{
    Direction = Import;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }
}

codeunit 60280 "XPI First Use Call Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XPI Log";
        GlobalPort: XmlPort "XPI Port";

    local procedure Initialize()
    var
        Row: Record "XPI Row";
    begin
        Row.DeleteAll();
        Log.Arm('', 0);
    end;

    local procedure AddRow(Id: Integer; Name: Text)
    var
        Row: Record "XPI Row";
    begin
        Row.Id := Id;
        Row.Name := CopyStr(Name, 1, 30);
        Row.Insert();
    end;

    local procedure Failure(): Text
    begin
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ReadAll(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InStr: InStream;
        Line: Text;
        Result: Text;
    begin
        if not TempBlob.HasValue() then
            exit('empty');
        TempBlob.CreateInStream(InStr, TextEncoding::UTF16);
        while not InStr.EOS() do begin
            InStr.ReadText(Line);
            Result += Line;
        end;
        exit(Result);
    end;

    local procedure Source(var TempBlob: Codeunit "Temp Blob"; var InStr: InStream)
    var
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        OutStr.WriteText('<Root><V>in</V></Root>');
        TempBlob.CreateInStream(InStr);
    end;

    // ----- A TryFunction of the port as the first use -----

    [Test]
    procedure XPI_FirstUse_TryFunctionOfPort_NoError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('plain', TryCall('', 'plain', true));
        Observer.Observe('constant argument', TryCall('', 'const', true));
        Observer.Observe('called argument', TryCall('', 'mark', true));
        Observer.Observe('error of the procedure', TryCall('', 'fail', true));
        Observer.Verify();
    end;

    // The trigger raises an error; the call result is used.
    [Test]
    procedure XPI_FirstUse_TryFunctionOfPort_InitError_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Commit();
        Observer.Observe('plain', TryCall('error', 'plain', true));
        Observer.Observe('constant argument', TryCall('error', 'const', true));
        Observer.Observe('called argument', TryCall('error', 'mark', true));
        Observer.Observe('condition', TryCall('error', 'if', true));
        Observer.Verify();
    end;

    // The same as a statement: the result is not used.
    [Test]
    procedure XPI_FirstUse_TryFunctionOfPort_InitError_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Commit();
        Observer.Observe('plain', TryCall('error', 'plain', false));
        Observer.Observe('constant argument', TryCall('error', 'const', false));
        Observer.Observe('called argument', TryCall('error', 'mark', false));
        Observer.Verify();
    end;

    local procedure TryCall(What: Text; Step: Text; UseResult: Boolean) Result: Text
    var
        Port: XmlPort "XPI Try Port";
    begin
        Log.Arm(What, 1);
        ClearLastError();
        if TryCallTwice(Port, Step, UseResult) then
            Result := 'ok'
        else
            Result := Failure();
        Result += ' last ' + GetLastErrorText() + ' [' + Log.Take() + ']';
    end;

    [TryFunction]
    local procedure TryCallTwice(var Port: XmlPort "XPI Try Port"; Step: Text; UseResult: Boolean)
    var
        Ok: Boolean;
        i: Integer;
    begin
        for i := 1 to 2 do
            if UseResult then begin
                case Step of
                    'plain':
                        Ok := Port.TryPlain();
                    'const':
                        Ok := Port.TryArg('c');
                    'mark':
                        Ok := Port.TryArg(Log.Mark('[arg]'));
                    'fail':
                        Ok := Port.TryFail();
                    'if':
                        if Port.TryPlain() then
                            Ok := true
                        else
                            Ok := false;
                end;
                Log.Add('ret ' + Format(Ok, 0, 9));
            end else
                case Step of
                    'plain':
                        Port.TryPlain();
                    'const':
                        Port.TryArg('c');
                    'mark':
                        Port.TryArg(Log.Mark('[arg]'));
                end;
    end;

    // ----- A variable a procedure returned, used at once -----

    [Test]
    procedure XPI_FirstUse_ReturnedVariable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        TakeUnused(Make(false));
        Observer.Observe('argument, nothing uses it', Log.Take());
        TakeUsed(Make(false));
        Observer.Observe('argument, the callee uses it', Log.Take());
        TakeUsed(Make(true));
        Observer.Observe('argument, used before', Log.Take());
        Make(false).SetVal('x');
        Observer.Observe('receiver', Log.Take());
        Make(false);
        Observer.Observe('dropped', Log.Take());
        TakeUnused(PassThrough());
        Observer.Observe('returned twice', Log.Take());
        TakeUnused(ExitLocal());
        Observer.Observe('exit with an unused local', Log.Take());
        TakeUnused(ExitGlobal());
        TakeUsed(ExitGlobal());
        Observer.Observe('exit with an unused global, twice', Log.Take());
        Observer.Verify();
    end;

    local procedure Make(UseIt: Boolean) Port: XmlPort "XPI Port"
    begin
        Log.Add('[make]');
        if UseIt then
            Port.SetVal('made');
    end;

    local procedure PassThrough(): XmlPort "XPI Port"
    begin
        exit(Make(false));
    end;

    local procedure ExitLocal(): XmlPort "XPI Port"
    var
        Port: XmlPort "XPI Port";
    begin
        Log.Add('[exit]');
        exit(Port);
    end;

    local procedure ExitGlobal(): XmlPort "XPI Port"
    begin
        Log.Add('[exit]');
        exit(GlobalPort);
    end;

    local procedure TakeUnused(Port: XmlPort "XPI Port")
    begin
        Log.Add('[taken]');
    end;

    local procedure TakeUsed(Port: XmlPort "XPI Port")
    begin
        Log.Add('[taken]');
        Port.GetVal();
    end;

    // ----- Import of an export-only port, Export of an import-only port -----

    [Test]
    procedure XPI_FirstUse_WrongDirection()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Commit();
        Observer.Observe('import', WrongDirection('', 'import'));
        Observer.Observe('import result', WrongDirection('', 'importret'));
        Observer.Observe('import with source', WrongDirection('', 'source'));
        Observer.Observe('import, error in the trigger', WrongDirection('error', 'import'));
        Observer.Observe('import, quit in the trigger', WrongDirection('quit', 'import'));
        Observer.Observe('static import', WrongDirection('', 'static'));
        Observer.Observe('static import result', WrongDirection('', 'staticret'));
        Observer.Observe('export', WrongDirection('', 'export'));
        Observer.Observe('export result', WrongDirection('', 'exportret'));
        Observer.Observe('export with destination', WrongDirection('', 'dest'));
        Observer.Observe('static export', WrongDirection('', 'staticexport'));
        Observer.Observe('static export result', WrongDirection('', 'staticexportret'));
        Observer.Verify();
    end;

    // The same calls with the result used, on ports without OnInitXmlPort.
    [Test]
    procedure XPI_WrongDirection_PortWithoutTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Commit();
        Observer.Observe('import result', WrongDirection('', 'plainimport'));
        Observer.Observe('static import result', WrongDirection('', 'plainstaticimport'));
        Observer.Observe('export result', WrongDirection('', 'plainexport'));
        Observer.Observe('static export result', WrongDirection('', 'plainstaticexport'));
        Observer.Verify();
    end;

    local procedure WrongDirection(What: Text; Step: Text) Result: Text
    begin
        Log.Arm(What, 1);
        ClearLastError();
        if TryWrongDirection(Step) then
            Result := 'ok'
        else
            Result := Failure();
        Result += ' [' + Log.Take() + ']';
    end;

    [TryFunction]
    local procedure TryWrongDirection(Step: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        ExportOnly: XmlPort "XPI Export Only Port";
        ImportOnly: XmlPort "XPI Import Only Port";
        ExportPlain: XmlPort "XPI Export Only Plain";
        ImportPlain: XmlPort "XPI Import Only Plain";
        InStr: InStream;
        OutStr: OutStream;
        Ok: Boolean;
    begin
        Source(TempBlob, InStr);
        if Step in ['dest', 'staticexport', 'staticexportret', 'plainstaticexport'] then
            TempBlob.CreateOutStream(OutStr);
        case Step of
            'import':
                ExportOnly.Import();
            'importret':
                Ok := ExportOnly.Import();
            'source':
                begin
                    ExportOnly.SetSource(InStr);
                    Log.Add('[import]');
                    ExportOnly.Import();
                end;
            'static':
                Xmlport.Import(Xmlport::"XPI Export Only Port", InStr);
            'staticret':
                Ok := Xmlport.Import(Xmlport::"XPI Export Only Port", InStr);
            'export':
                ImportOnly.Export();
            'exportret':
                Ok := ImportOnly.Export();
            'dest':
                begin
                    ImportOnly.SetDestination(OutStr);
                    Log.Add('[export]');
                    ImportOnly.Export();
                end;
            'staticexport':
                Xmlport.Export(Xmlport::"XPI Import Only Port", OutStr);
            'plainimport':
                Ok := ExportPlain.Import();
            'plainstaticimport':
                Ok := Xmlport.Import(Xmlport::"XPI Export Only Plain", InStr);
            'plainexport':
                Ok := ImportPlain.Export();
            'plainstaticexport':
                Ok := Xmlport.Export(Xmlport::"XPI Import Only Plain", OutStr);
            'staticexportret':
                Ok := Xmlport.Export(Xmlport::"XPI Import Only Port", OutStr);
        end;
        Log.Add('ret ' + Format(Ok, 0, 9));
    end;

    // ----- Static calls -----

    // The trigger filters its table element to row 2.
    [Test]
    procedure XPI_StaticExport_InitFilter_AndRecord()
    var
        Row: Record "XPI Row";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AddRow(1, 'a');
        AddRow(2, 'b');
        AddRow(3, 'c');
        Commit();
        Observer.Observe('no record', StaticExport('filter', Row, false));
        Observer.Observe('record without filter', StaticExport('filter', Row, true));
        Row.SetRange(Id, 1);
        Observer.Observe('record filtered to 1', StaticExport('filter', Row, true));
        Row.Reset();
        Row.SetRange(Name, 'a', 'b');
        Observer.Observe('record filtered on the name', StaticExport('filter', Row, true));
        Observer.Verify();
    end;

    local procedure StaticExport(What: Text; var Row: Record "XPI Row"; WithRecord: Boolean) Result: Text
    begin
        Log.Arm(What, 1);
        ClearLastError();
        if TryStaticExport(Row, WithRecord) then
            Result := 'ok'
        else
            Result := Failure();
        Result += ' [' + Log.Take() + ']';
    end;

    [TryFunction]
    local procedure TryStaticExport(var Row: Record "XPI Row"; WithRecord: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        if WithRecord then
            Xmlport.Export(Xmlport::"XPI Port", OutStr, Row)
        else
            Xmlport.Export(Xmlport::"XPI Port", OutStr);
    end;

    // A static Import after a write that is not committed, for each end of the trigger, with the result used and not used.
    [Test]
    procedure XPI_StaticImport_AfterWrite_EachEnd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        AddRow(1, 'a');
        Observer.Observe('quit, result', StaticImport('quit', true));
        Observer.Observe('skip, result', StaticImport('skip', true));
        Observer.Observe('break, result', StaticImport('break', true));
        Observer.Observe('error, result', StaticImport('error', true));
        Observer.Observe('quit, statement', StaticImport('quit', false));
        Observer.Observe('normal, statement', StaticImport('', false));
        Observer.Verify();
    end;

    local procedure StaticImport(What: Text; UseResult: Boolean) Result: Text
    begin
        Log.Arm(What, 1);
        ClearLastError();
        if TryStaticImport(UseResult) then
            Result := 'ok'
        else
            Result := Failure();
        Result += ' [' + Log.Take() + ']';
    end;

    [TryFunction]
    local procedure TryStaticImport(UseResult: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        Ok: Boolean;
    begin
        Source(TempBlob, InStr);
        if UseResult then begin
            Ok := Xmlport.Import(Xmlport::"XPI Port", InStr);
            Log.Add('ret ' + Format(Ok, 0, 9));
        end else
            Xmlport.Import(Xmlport::"XPI Port", InStr);
    end;

    // ----- TextEncoding of an export: declared WINDOWS, set by the trigger, set by the caller -----

    [Test]
    procedure XPI_InitTextEncoding_Export()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('none', EncodedExport('', ''));
        Observer.Observe('trigger utf8', EncodedExport('utf8', ''));
        Observer.Observe('trigger utf16', EncodedExport('utf16', ''));
        Observer.Observe('caller utf8', EncodedExport('', 'utf8'));
        Observer.Observe('trigger utf8, caller windows', EncodedExport('utf8', 'windows'));
        Observer.Observe('trigger utf16, caller utf8', EncodedExport('utf16', 'utf8'));
        Observer.Observe('trigger utf8, static', EncodedExport('utf8', 'static'));
        Observer.Verify();
    end;

    // The Name is "e acute". The result holds the bytes of the file.
    local procedure EncodedExport(What: Text; Caller: Text) Result: Text
    var
        Row: Record "XPI Row";
        TempBlob: Codeunit "Temp Blob";
        InStr: InStream;
        Value: Text[1];
        One: Byte;
        Number: Integer;
    begin
        Row.DeleteAll();
        Value[1] := 233;
        AddRow(1, Value);
        Log.Arm(What, 1);
        ClearLastError();
        if TryEncodedExport(TempBlob, Caller) then
            Result := 'ok'
        else
            Result := Failure();
        Result += ' [' + Log.Take() + ']';
        TempBlob.CreateInStream(InStr);
        while InStr.Read(One) > 0 do begin
            Number := One;
            Result += ' ' + Format(Number, 0, 9);
        end;
    end;

    [TryFunction]
    local procedure TryEncodedExport(var TempBlob: Codeunit "Temp Blob"; Caller: Text)
    var
        Port: XmlPort "XPI Encoding Port";
        OutStr: OutStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        if Caller = 'static' then begin
            Xmlport.Export(Xmlport::"XPI Encoding Port", OutStr);
            exit;
        end;
        Port.SetDestination(OutStr);
        case Caller of
            'utf8':
                Port.TextEncoding(TextEncoding::UTF8);
            'windows':
                Port.TextEncoding(TextEncoding::Windows);
        end;
        Port.Export();
    end;
}
