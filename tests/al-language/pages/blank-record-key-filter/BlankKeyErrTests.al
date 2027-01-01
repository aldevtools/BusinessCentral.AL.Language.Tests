// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Each test is one route and one raise point; inside it kind 0 (no error, the control) to 5 run one after the other.
// Kinds: 1 TestField, 2 divide by zero, 3 FieldError, 4 Error, 5 duplicate Insert.
// Routes: 1 RunModal, 2 Page.Run, 3 TestPage trap, 4 OpenEdit with SourceTableView, 5 OpenEdit with an OnOpenPage filter.
// Raise points: 1 field OnValidate, 2 page OnNewRecord, 3 table extension validate trigger, 4 validate subscriber, 5 page extension OnNewRecord.
codeunit 51315 "BKM Err Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BKM Err Log";
        Assert: Codeunit Assert;
        Passed: Record "BKM Line";

    local procedure Matrix(Route: Integer; Point: Integer)
    var
        Kind: Integer;
    begin
        Log.Reset();
        for Kind := 0 to 5 do begin
            Passed.Reset();
            Passed.DeleteAll();
            Commit();
            Clear(Passed);
            if Route <= 3 then
                Passed.SetRange("Doc No.", 'D');
            Log.Cell(Point, Kind);
            Log.Add(Format(Kind) + ':');
            ClearLastError();
            asserterror Open(Route);
            if GetLastErrorText() <> 'END' then
                Log.Add(' !' + GetLastErrorCode() + ':' + CopyStr(GetLastErrorText(), 1, 110));
            if Route <= 3 then
                Log.Add(' L=' + Passed."Doc No.");
            Log.Add('; ');
        end;
        Assert.AreEqual(Expected(Route, Point), Log.Get(), 'What the open did for each error kind');
    end;

    // What BC did: only Error() (kind 4) is held and leaves the page open with the key value on the record. Every other kind
    // ends the open. The trigger chain runs up to the point that raises.
    local procedure Expected(Route: Integer; Point: Integer) Result: Text
    var
        Chain: Text;
        Tail: Text;
        PageName: Text;
        Kind: Integer;
    begin
        case Point of
            1:
                Chain := 'V';
            2:
                Chain := 'VXSN';
            3:
                Chain := 'VX';
            4:
                Chain := 'VXS';
            5:
                Chain := 'VXSNE';
        end;
        case Route of
            4:
                PageName := 'BKM Err View';
            5:
                PageName := 'BKM Err Open';
            else
                PageName := 'BKM Err';
        end;
        Tail := '; ';
        if Route <= 3 then
            Tail := ' L=; ';
        for Kind := 0 to 5 do begin
            Result += Format(Kind) + ':';
            case Kind of
                0:
                    Result += 'VXSNEa' + Shown(Route, '', '') + ' q=D r=1';
                1:
                    if Route = 1 then
                        Result += Chain + ' !ClientPageAbort:FormAbort:Other must have a value in BKM Line: Doc No.=D, Line No.=0. It cannot be zero or empty.'
                    else
                        Result += Chain + ' !FormAbort:TestField:Page ' + PageName + ' has to close.';
                2:
                    if Route = 1 then
                        Result += Chain + ' !ClientPageAbort:FormAbort:Attempted to divide by zero.'
                    else
                        Result += Chain + ' !FormAbort:AL:Page ' + PageName + ' has to close.';
                3:
                    Result += Chain + ' !NCLCSRTS:TableErrorStr:You must specify Other in BKM Line Doc No.=''D'',Line No.=''0''.';
                4:
                    Result += Chain + Shown(Route, 'Dialog:TargetInvocation', 'BOOM') + ' q=D r=1';
                5:
                    Result += Chain + ' !DB:RecordExists:The record in table BKM Mark already exists. Identification fields and values: N=''999''';
            end;
            Result += Tail;
        end;
    end;

    // The handler of RunModal logs code and text, the handler of Page.Run the code, and the other routes log the code after the open.
    local procedure Shown(Route: Integer; Code: Text; Text: Text): Text
    begin
        case Route of
            1:
                exit(' h[' + Code + '|' + Text + ']');
            2:
                exit(' h[' + Code + ']');
        end;
        exit(' o[' + Code + ']');
    end;

    local procedure Open(Route: Integer)
    var
        Mark: Record "BKM Mark";
        P: TestPage "BKM Err";
        PView: TestPage "BKM Err View";
        POpen: TestPage "BKM Err Open";
    begin
        case Route of
            1:
                Page.RunModal(Page::"BKM Err", Passed);
            2:
                Page.Run(Page::"BKM Err", Passed);
            3:
                begin
                    P.Trap();
                    Page.Run(Page::"BKM Err", Passed);
                    Log.Add(' o[' + GetLastErrorCode() + ']');
                    P.Close();
                end;
            4:
                begin
                    PView.OpenEdit();
                    Log.Add(' o[' + GetLastErrorCode() + ']');
                    PView.Close();
                end;
            5:
                begin
                    POpen.OpenEdit();
                    Log.Add(' o[' + GetLastErrorCode() + ']');
                    POpen.Close();
                end;
        end;
        Log.Add(' r=' + Format(Mark.Count()));
        Error('END');
    end;

    [ModalPageHandler]
    procedure ModalH(var P: TestPage "BKM Err")
    begin
        Log.Add(' h[' + GetLastErrorCode() + '|' + CopyStr(GetLastErrorText(), 1, 40) + ']');
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BKM Err")
    begin
        Log.Add(' h[' + GetLastErrorCode() + ']');
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ModalH')]
    procedure RunModalFieldValidate()
    begin
        Matrix(1, 1);
    end;

    [Test]
    [HandlerFunctions('ModalH')]
    procedure RunModalNewRecord()
    begin
        Matrix(1, 2);
    end;

    [Test]
    [HandlerFunctions('ModalH')]
    procedure RunModalTableExtension()
    begin
        Matrix(1, 3);
    end;

    [Test]
    [HandlerFunctions('ModalH')]
    procedure RunModalSubscriber()
    begin
        Matrix(1, 4);
    end;

    [Test]
    [HandlerFunctions('ModalH')]
    procedure RunModalPageExtension()
    begin
        Matrix(1, 5);
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure PageRunFieldValidate()
    begin
        Matrix(2, 1);
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure PageRunNewRecord()
    begin
        Matrix(2, 2);
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure PageRunTableExtension()
    begin
        Matrix(2, 3);
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure PageRunSubscriber()
    begin
        Matrix(2, 4);
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure PageRunPageExtension()
    begin
        Matrix(2, 5);
    end;

    [Test]
    procedure TrapFieldValidate()
    begin
        Matrix(3, 1);
    end;

    [Test]
    procedure TrapNewRecord()
    begin
        Matrix(3, 2);
    end;

    [Test]
    procedure TrapTableExtension()
    begin
        Matrix(3, 3);
    end;

    [Test]
    procedure TrapSubscriber()
    begin
        Matrix(3, 4);
    end;

    [Test]
    procedure TrapPageExtension()
    begin
        Matrix(3, 5);
    end;

    [Test]
    procedure ViewOpenEditFieldValidate()
    begin
        Matrix(4, 1);
    end;

    [Test]
    procedure ViewOpenEditNewRecord()
    begin
        Matrix(4, 2);
    end;

    [Test]
    procedure ViewOpenEditTableExtension()
    begin
        Matrix(4, 3);
    end;

    [Test]
    procedure ViewOpenEditSubscriber()
    begin
        Matrix(4, 4);
    end;

    [Test]
    procedure ViewOpenEditPageExtension()
    begin
        Matrix(4, 5);
    end;

    [Test]
    procedure OnOpenFilterOpenEditFieldValidate()
    begin
        Matrix(5, 1);
    end;

    [Test]
    procedure OnOpenFilterOpenEditNewRecord()
    begin
        Matrix(5, 2);
    end;

    [Test]
    procedure OnOpenFilterOpenEditTableExtension()
    begin
        Matrix(5, 3);
    end;

    [Test]
    procedure OnOpenFilterOpenEditSubscriber()
    begin
        Matrix(5, 4);
    end;

    [Test]
    procedure OnOpenFilterOpenEditPageExtension()
    begin
        Matrix(5, 5);
    end;
}
