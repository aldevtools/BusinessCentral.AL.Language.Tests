// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: own objects in StepSaveSystemIdObjects.al
// Probe (al-runner issue 6924, pull request 11114): what a test page does when the save before a step raises the SystemId error.
//   StepSave_<page type>_<step>_<kind>: kind SID assigns Rec.SystemId in OnModifyRecord, NONE does not. Each cell has the answer of the
//   step, the last error, the page's error count, the row it shows, the stored rows and the triggers that ran, then the same for Close.
//   Measured in standalone apps on BC 28.5.
// BC versions: 27, 28, 29

codeunit 80685 "LT XN7G Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "LT XN7G State";
        Got: Text;

    local procedure Init()
    var
        X: Record "LT XN7G Row";
        I: Integer;
    begin
        State.Arm('');
        Got := '';
        X.DeleteAll();
        for I := 1 to 3 do begin
            X.Init();
            X.K := 'R' + Format(I);
            X.Val := 'v' + Format(I);
            X.Insert();
        end;
        Commit();
    end;

    local procedure Last(): Text
    begin
        exit(GetLastErrorCode() + '/' + CopyStr(ConvertStr(GetLastErrorText(), '\', '_'), 1, 130));
    end;

    local procedure Db() R: Text
    var
        X: Record "LT XN7G Row";
    begin
        if X.FindSet() then
            repeat
                R += X.Val + ',';
            until X.Next() = 0;
    end;

    [Test]
    procedure StepSave_Card_Prev_NONE()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.Previous());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R1/v1 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Prev_SID()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            Got += 'mv=' + Format(C.Previous());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=No le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Next_NONE()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.Next());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R3/v3 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Next_SID()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            Got += 'mv=' + Format(C.Next());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=No le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_First_NONE()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.First());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R1/v1 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Last_NONE()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.Last());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R3/v3 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Key_NONE()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.GoToKey('R3'));
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R3/v3 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Rec_NONE()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.GoToRecord(X));
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R3/v3 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Act_NONE()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            C.Act.Invoke();
            Got += 'mv=ok';
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=ok le=/ pe=0 at=R2/pg db=v1,pg,v3, log=pM,tM,act, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Act_SID()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            C.Act.Invoke();
            Got += 'mv=ok';
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=ok le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_List_Prev_NONE()
    var
        C: TestPage "LT XN7G List";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.Previous());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R1/v1 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_List_Next_NONE()
    var
        C: TestPage "LT XN7G List";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.Next());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R3/v3 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_List_First_NONE()
    var
        C: TestPage "LT XN7G List";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.First());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R1/v1 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_List_Last_NONE()
    var
        C: TestPage "LT XN7G List";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.Last());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R3/v3 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_List_Key_NONE()
    var
        C: TestPage "LT XN7G List";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.GoToKey('R3'));
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R3/v3 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_List_Rec_NONE()
    var
        C: TestPage "LT XN7G List";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            Got += 'mv=' + Format(C.GoToRecord(X));
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=Yes le=/ pe=0 at=R3/v3 db=v1,pg,v3, log=pM,tM, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_List_Act_NONE()
    var
        C: TestPage "LT XN7G List";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('NONE');
            ClearLastError();
            C.Act.Invoke();
            Got += 'mv=ok';
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=ok le=/ pe=0 at=R2/pg db=v1,pg,v3, log=pM,tM,act, cl=ok log= db=v1,pg,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_List_Act_SID()
    var
        C: TestPage "LT XN7G List";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            C.Act.Invoke();
            Got += 'mv=ok';
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=ok le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Doc_Act_SID()
    var
        C: TestPage "LT XN7G Doc";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            C.Act.Invoke();
            Got += 'mv=ok';
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=ok le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Ws_Act_SID()
    var
        C: TestPage "LT XN7G Ws";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            C.Act.Invoke();
            Got += 'mv=ok';
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=ok le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_None_Act_SID()
    var
        C: TestPage "LT XN7G None";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            C.Act.Invoke();
            Got += 'mv=ok';
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=ok le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Prev_SID_F()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            Got += 'mv=' + Format(C.Previous());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            State.Arm('NONE'); C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=No le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Card_Next_SID_F()
    var
        C: TestPage "LT XN7G Card";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            Got += 'mv=' + Format(C.Next());
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            State.Arm('NONE'); C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=No le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;

    [Test]
    procedure StepSave_Host_PartAct_SID()
    var
        C: TestPage "LT XN7G Host";
        X: Record "LT XN7G Row";
    begin
        Init();
        asserterror begin
            C.OpenEdit();
            C.GoToKey('R2');
            X.Get('R3');
            C.Val.SetValue('pg');
            State.Arm('SID');
            ClearLastError();
            C.Lines.Act.Invoke();
            Got += 'mv=ok';
            Got += ' le=' + Last() + ' pe=' + Format(C.ValidationErrorCount()) + ' at=' + C.K.Value() + '/' + C.Val.Value() + ' db=' + Db() + ' log=' + State.Take();
            C.Close(); Got += ' cl=ok log=' + State.Take() + ' db=' + Db();
            Error('END');
        end;
        Assert.AreEqual('mv=ok le=19@1438/You cannot change the value of the SystemId field.__Table: LT XN7G Row__Identification fields and values:_K=''R2'' pe=1 at=R2/pg db=v1,v2,v3, log=pM,tM,act, cl=ok log= db=v1,v2,v3, | END=Dialog/END', StrSubstNo('%1 | END=%2', Got, Last()), 'answers');
    end;
}
