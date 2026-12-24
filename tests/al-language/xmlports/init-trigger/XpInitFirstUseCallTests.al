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
        Observer.Expect('plain', 'ok last  [init ;plain;ret true;plain;ret true;]');
        Observer.Expect('constant argument', 'ok last  [init ;arg c;ret true;arg c;ret true;]');
        Observer.Expect('called argument', 'ok last  [init ;[arg];arg [arg];ret true;[arg];arg [arg];ret true;]');
        Observer.Expect('error of the procedure', 'ok last procedure failed [init ;fail;ret false;fail;ret false;]');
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
        Observer.Expect('plain', 'ok last init failed [init error;ret false;init;plain;ret true;]');
        Observer.Expect('constant argument', 'ok last init failed [init error;ret false;init;arg c;ret true;]');
        Observer.Expect('called argument', 'ok last init failed [init error;ret false;init;[arg];arg [arg];ret true;]');
        Observer.Expect('condition', 'ok last init failed [init error;ret false;init;plain;ret true;]');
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
        Observer.Expect('plain', 'error:init failed|Dialog last init failed [init error;]');
        Observer.Expect('constant argument', 'error:init failed|Dialog last init failed [init error;]');
        Observer.Expect('called argument', 'error:init failed|Dialog last init failed [init error;]');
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
        Observer.Expect('argument, nothing uses it', '[make];[taken];');
        Observer.Expect('argument, the callee uses it', '[make];[taken];init;init end;get i;');
        Observer.Expect('argument, used before', '[make];init;init end;set made;[taken];get made;');
        Observer.Expect('receiver', '[make];init;init end;set x;');
        Observer.Expect('dropped', '[make];');
        Observer.Expect('returned twice', '[make];init;init end;[taken];');
        Observer.Expect('exit with an unused local', '[exit];init;init end;[taken];');
        Observer.Expect('exit with an unused global, twice', '[exit];init;init end;[taken];[exit];[taken];get i;');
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
        Observer.Expect('import', 'error:The XMLPort ''XPI Export Only Port'' is designed for export only.|XmlPortExportDirection [init ;]');
        Observer.Expect('import result', 'error:The XMLPort ''XPI Export Only Port'' is designed for export only.|XmlPortExportDirection [init ;]');
        Observer.Expect('import with source', 'error:The XMLPort ''XPI Export Only Port'' is designed for export only.|XmlPortExportDirection [init ;[import];]');
        Observer.Expect('import, error in the trigger', 'error:init failed|Dialog [init error;]');
        Observer.Expect('import, quit in the trigger', 'ok [init quit;ret false;]');
        Observer.Expect('static import', 'error:The XMLPort ''XPI Export Only Port'' is designed for export only.|XmlPortExportDirection [init ;]');
        Observer.Expect('static import result', 'ok [init ;ret false;]');
        Observer.Expect('export', 'error:The XMLPort ''XPI Import Only Port'' is designed for import only.|XmlPortImportDirection [init ;]');
        Observer.Expect('export result', 'ok [init ;ret false;]');
        Observer.Expect('export with destination', 'error:The XMLPort ''XPI Import Only Port'' is designed for import only.|XmlPortImportDirection [init ;[export];]');
        Observer.Expect('static export', 'error:The XMLPort ''XPI Import Only Port'' is designed for import only.|XmlPortImportDirection [init ;]');
        Observer.Expect('static export result', 'ok [init ;ret false;]');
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
        Observer.Expect('import result', 'error:The XMLPort ''XPI Export Only Plain'' is designed for export only.|XmlPortExportDirection []');
        Observer.Expect('static import result', 'ok [ret false;]');
        Observer.Expect('export result', 'ok [ret false;]');
        Observer.Expect('static export result', 'ok [ret false;]');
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
        Observer.Expect('no record', 'ok [init filter;init end;pre i;row 2;post i;]');
        Observer.Expect('record without filter', 'ok [init filter;init end;pre i;row 1;row 2;row 3;post i;]');
        Observer.Expect('record filtered to 1', 'ok [init filter;init end;pre i;row 1;post i;]');
        Observer.Expect('record filtered on the name', 'ok [init filter;init end;pre i;row 1;row 2;post i;]');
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
        Observer.Expect('quit, result', 'ok [init quit;ret true;]');
        Observer.Expect('skip, result', 'ok [init skip;ret false;]');
        Observer.Expect('break, result', 'ok [init break;ret false;]');
        Observer.Expect('error, result', 'ok [init error;ret false;]');
        Observer.Expect('quit, statement', 'ok [init quit;]');
        Observer.Expect('normal, statement', 'ok [init ;init end;pre i;v in;post i;]');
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

    // ----- A static call whose trigger inserts row 77 and then fails, with the result used -----

    [Test]
    procedure XPI_StaticCalls_ErrorAfterInsert_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('export', StaticErrorAfterInsert(false, true));
        Observer.Observe('import', StaticErrorAfterInsert(false, false));
        Observer.Observe('export, own row before', StaticErrorAfterInsert(true, true));
        Observer.Observe('import, own row before', StaticErrorAfterInsert(true, false));
        Observer.Expect('export', 'ret false [init inserterror;] error:init failed after insert|Dialog rows 77');
        Observer.Expect('import', 'ret false [init inserterror;] error:init failed after insert|Dialog rows 77');
        Observer.Expect('export, own row before', 'ret false [init inserterror;] error:init failed after insert|Dialog rows 1 77');
        Observer.Expect('import, own row before', 'ret false [init inserterror;] error:init failed after insert|Dialog rows 1 77');
        Observer.Verify();
    end;

    local procedure StaticErrorAfterInsert(RowBefore: Boolean; DoExport: Boolean) Result: Text
    var
        SourceBlob: Codeunit "Temp Blob";
        TargetBlob: Codeunit "Temp Blob";
        Row: Record "XPI Row";
        InStr: InStream;
        OutStr: OutStream;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Commit();
        Source(SourceBlob, InStr);
        TargetBlob.CreateOutStream(OutStr);
        Log.Arm('inserterror', 1);
        ClearLastError();
        if RowBefore then
            AddRow(1, 'a');
        if DoExport then
            Ok := Xmlport.Export(Xmlport::"XPI Port", OutStr)
        else
            Ok := Xmlport.Import(Xmlport::"XPI Port", InStr);
        Result := 'ret ' + Format(Ok, 0, 9) + ' [' + Log.Take() + '] ' + Failure() + ' rows';
        if Row.FindSet() then
            repeat
                Result += ' ' + Format(Row.Id);
            until Row.Next() = 0;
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
        Observer.Expect('none', 'ok [init ;] 34 49 34 44 34 233 34');
        Observer.Expect('trigger utf8', 'ok [init utf8;] 239 187 191 34 49 34 44 34 195 169 34');
        Observer.Expect('trigger utf16', 'ok [init utf16;] 255 254 34 0 49 0 34 0 44 0 34 0 233 0 34 0');
        Observer.Expect('caller utf8', 'ok [init ;] 239 187 191 34 49 34 44 34 195 169 34');
        Observer.Expect('trigger utf8, caller windows', 'ok [init utf8;] 34 49 34 44 34 233 34');
        Observer.Expect('trigger utf16, caller utf8', 'ok [init utf16;] 239 187 191 34 49 34 44 34 195 169 34');
        Observer.Expect('trigger utf8, static', 'ok [init utf8;] 239 187 191 34 49 34 44 34 195 169 34');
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
