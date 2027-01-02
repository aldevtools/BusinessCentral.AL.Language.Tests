// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: own objects in XRecNestedMatrixSidNullObjects.al
// Probe (al-runner issue 6924, pull request 11114): the SystemId of a record variable before an Insert, in OnInsert and
//   in the stored row, after a Get and a failed Insert whose result is used, and the same Insert in a TryFunction.
//   P = Insert(true), S = Insert(true, true) with a Modify in OnInsert; PQ, SQ = the same without the Modify.
//   b = the id before the Insert, t = Rec in OnInsert, x = xRec in OnInsert, ok = stored row / variable after it,
//   e = the error (SID = the SystemId cannot be changed, NE = the row NEW does not exist; both texts compared whole).
//   held = the id of the row that was read, trig = the id seen in OnInsert, other = another id, null = no id.
//   A cell with neither ok nor e: the Insert returned and the read of row NEW after it raised an error, whose text the
//   probe does not record. A source in a TryFunction ends in an error of its own, asserted whole.
//   Measured in a standalone app on BC 28.5.
// BC versions: 27, 28, 29

codeunit 80609 "LT XN7N Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Setup: Codeunit "LT XN7N Setup";

    // P = Insert(true), S = Insert(true, true), with a Modify in OnInsert; PQ, SQ = the same without the Modify.
    // b = SystemId before the Insert, t = in OnInsert, x = xRec in OnInsert, ok = stored row / variable, e = error.
    local procedure Observe(Source: Text; Want: Text)
    begin
        Assert.AreEqual(Want, StrSubstNo('P=%1;S=%2;PQ=%3;SQ=%4;', Cell(Source, true, false), Cell(Source, true, true), Cell(Source, false, false), Cell(Source, false, true)), Source);
    end;

    local procedure Cell(Source: Text; Modifies: Boolean; WithId: Boolean) Out: Text
    var
        Row: Record "LT XN7N Row";
        Stored: Record "LT XN7N Row";
        Held: Guid;
        Ok: Boolean;
    begin
        Setup.Disarm();
        Stored.DeleteAll();
        Stored.K := 'OUT';
        Stored.Insert();
        Held := Stored.SystemId;
        Clear(Stored);
        Stored.K := 'EX';
        Stored.Insert();
        Clear(Stored);
        Commit();
        case Source of
            'Null':
                ;
            'Get', 'GetTry':
                Row.Get('OUT');
            'GetClearId':
                begin
                    Row.Get('OUT');
                    Clear(Row.SystemId);
                end;
            'GetInit':
                begin
                    Row.Get('OUT');
                    Row.Init();
                end;
            'GetFail', 'GetFailTry':
                begin
                    Row.Get('OUT');
                    Row.K := 'EX';
                    if Row.Insert() then;
                end;
            'GetFailTrue':
                begin
                    Row.Get('OUT');
                    Row.K := 'EX';
                    if Row.Insert(true) then;
                end;
            'GetFailKeep':
                begin
                    Row.Get('OUT');
                    Row.K := 'EX';
                    if Row.Insert(false, true) then;
                end;
            'GetFailTrueKeep':
                begin
                    Row.Get('OUT');
                    Row.K := 'EX';
                    if Row.Insert(true, true) then;
                end;
        end;
        Row.K := 'NEW';
        Row.Val := 'buf';
        Setup.Arm(Modifies, Held);
        Out := 'b:' + Setup.Name(Row.SystemId);
        if Source in ['GetTry', 'GetFailTry'] then begin
            Ok := TryInsert(Row, WithId);
            if Ok then
                Out += Written(Row);
        end else
            asserterror
            begin
                if WithId then
                    Row.Insert(true, true)
                else
                    Row.Insert(true);
                Ok := true;
                Out += Written(Row);
                Error('done');
            end;
        Out += ',t:' + Setup.Name(Setup.TriggerId()) + ',x:' + Setup.Name(Setup.XTriggerId());
        if not Ok then
            Out += ',e:' + Short(GetLastErrorText());
        Setup.Disarm();
    end;

    local procedure Written(var Row: Record "LT XN7N Row"): Text
    var
        Stored: Record "LT XN7N Row";
    begin
        Stored.Get('NEW');
        exit(',ok:' + Setup.Name(Stored.SystemId) + '/' + Setup.Name(Row.SystemId));
    end;

    [TryFunction]
    local procedure TryInsert(var Row: Record "LT XN7N Row"; WithId: Boolean)
    begin
        if WithId then
            Row.Insert(true, true)
        else
            Row.Insert(true);
    end;

    local procedure Short(Message: Text): Text
    begin
        case Message of
            'You cannot change the value of the SystemId field.\\Table: LT XN7N Row\\Identification fields and values:\K=''NEW''':
                exit('SID');
            'The LT XN7N Row does not exist. Identification fields and values: K=''NEW''':
                exit('NE');
        end;
        exit(CopyStr(ConvertStr(Message, ';=', '..'), 1, 120));
    end;

    [Test]
    procedure SidNull_Null()
    begin
        Observe('Null', 'P=b:null,t:trig,x:null,e:NE;S=b:null,t:trig,x:null,e:NE;PQ=b:null,ok:trig/trig,t:trig,x:null;SQ=b:null,ok:trig/trig,t:trig,x:null;');
    end;

    [Test]
    procedure SidNull_Get()
    begin
        Observe('Get', 'P=b:held,t:trig,x:held,e:SID;S=b:held,t:held,x:held,e:NE;PQ=b:held,ok:trig/trig,t:trig,x:held;SQ=b:held,t:held,x:held;');
    end;

    [Test]
    procedure SidNull_GetClearId()
    begin
        Observe('GetClearId', 'P=b:null,t:trig,x:null,e:SID;S=b:null,t:trig,x:null,e:SID;PQ=b:null,ok:trig/trig,t:trig,x:null;SQ=b:null,ok:trig/trig,t:trig,x:null;');
    end;

    [Test]
    procedure SidNull_GetInit()
    begin
        Observe('GetInit', 'P=b:null,t:trig,x:null,e:SID;S=b:null,t:trig,x:null,e:SID;PQ=b:null,ok:trig/trig,t:trig,x:null;SQ=b:null,ok:trig/trig,t:trig,x:null;');
    end;

    [Test]
    procedure SidNull_GetFail()
    begin
        Observe('GetFail', 'P=b:held,t:trig,x:held,e:SID;S=b:held,t:held,x:held,e:NE;PQ=b:held,ok:trig/trig,t:trig,x:held;SQ=b:held,t:held,x:held;');
    end;

    [Test]
    procedure SidNull_GetFailTrue()
    begin
        Observe('GetFailTrue', 'P=b:held,t:trig,x:held,e:SID;S=b:held,t:held,x:held,e:NE;PQ=b:held,ok:trig/trig,t:trig,x:held;SQ=b:held,t:held,x:held;');
    end;

    [Test]
    procedure SidNull_GetFailKeep()
    begin
        Observe('GetFailKeep', 'P=b:held,t:trig,x:held,e:SID;S=b:held,t:held,x:held,e:NE;PQ=b:held,ok:trig/trig,t:trig,x:held;SQ=b:held,t:held,x:held;');
    end;

    [Test]
    procedure SidNull_GetFailTrueKeep()
    begin
        Observe('GetFailTrueKeep', 'P=b:held,t:trig,x:held,e:SID;S=b:held,t:held,x:held,e:NE;PQ=b:held,ok:trig/trig,t:trig,x:held;SQ=b:held,t:held,x:held;');
    end;

    [Test]
    procedure SidNull_GetTry()
    begin
        asserterror Observe('GetTry', '');
        Assert.AreEqual('Call to the function ''INSERT'' is not allowed inside the call to ''Observe'' when it is used as a TryFunction.', GetLastErrorText(), 'GetTry');
    end;

    [Test]
    procedure SidNull_GetFailTry()
    begin
        asserterror Observe('GetFailTry', '');
        Assert.AreEqual('Call to the function ''INSERT'' is not allowed inside the call to ''Observe'' when it is used as a TryFunction.', GetLastErrorText(), 'GetFailTry');
    end;
}
