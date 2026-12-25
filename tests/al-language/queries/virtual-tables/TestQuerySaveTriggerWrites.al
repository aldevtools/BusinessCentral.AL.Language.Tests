// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: what stays of the rows OnBeforeOpen inserts during a save, with and without an error after the insert.
// Probe: every value was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

codeunit 61899 "Query Save Trigger Writes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        H: Codeunit "VTQ Change Helper";
        Sw: Codeunit "VTQ Change Switch";
        Opened: Boolean;
        Got: Boolean;
        Val: Integer;

    local procedure State(Ok: Text; var TempBlob: Codeunit "Temp Blob"): Text
    var
        Log: Record "VTQ Change Log";
        Own: Record "VTQ Change Row";
    begin
        exit(' save=' + Ok + ' log=' + Format(Log.Count()) + ' testrow=' + Format(Own.Get(99)) + ' rows=' + Format(Own.Count())
             + ' len=' + Format(TempBlob.Length()) + ' last=' + H.Err());
    end;

    [Test]
    procedure Fail_Var_Used_Clean()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Log Fail";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        
        ClearLastError();
        Ok := Q.SaveAsCsv(Out); S := State(Format(Ok), TempBlob);
        Assert.AreEqual('OBS  save=No log=1 testrow=No rows=3 len=9 last={Dialog:boom} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fail_Var_Used_Uncommitted()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Log Fail";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Own.Id := 99; Own.Insert();
        ClearLastError();
        Ok := Q.SaveAsCsv(Out); S := State(Format(Ok), TempBlob);
        Assert.AreEqual('OBS  save=No log=1 testrow=Yes rows=4 len=9 last={Dialog:boom} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fail_Var_Assert_Clean()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Log Fail";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        
        ClearLastError();
        asserterror Q.SaveAsCsv(Out); S := State('asserterror', TempBlob);
        Assert.AreEqual('OBS  save=asserterror log=0 testrow=No rows=3 len=9 last={Dialog:boom} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fail_Var_Assert_Uncommitted()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Log Fail";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Own.Id := 99; Own.Insert();
        ClearLastError();
        asserterror Q.SaveAsCsv(Out); S := State('asserterror', TempBlob);
        Assert.AreEqual('OBS  save=asserterror log=0 testrow=No rows=3 len=9 last={Dialog:boom} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fail_Static_Used_Clean()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        
        ClearLastError();
        Ok := Query.SaveAsCsv(Query::"VTQ Log Fail", Out); S := State(Format(Ok), TempBlob);
        Assert.AreEqual('OBS  save=No log=1 testrow=No rows=3 len=9 last={Dialog:boom} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fail_Static_Used_Uncommitted()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Own.Id := 99; Own.Insert();
        ClearLastError();
        Ok := Query.SaveAsCsv(Query::"VTQ Log Fail", Out); S := State(Format(Ok), TempBlob);
        Assert.AreEqual('OBS  save=No log=1 testrow=Yes rows=4 len=9 last={Dialog:boom} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fail_Static_Assert_Clean()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        
        ClearLastError();
        asserterror Query.SaveAsCsv(Query::"VTQ Log Fail", Out); S := State('asserterror', TempBlob);
        Assert.AreEqual('OBS  save=asserterror log=0 testrow=No rows=3 len=9 last={Dialog:boom} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fail_Static_Assert_Uncommitted()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Own.Id := 99; Own.Insert();
        ClearLastError();
        asserterror Query.SaveAsCsv(Query::"VTQ Log Fail", Out); S := State('asserterror', TempBlob);
        Assert.AreEqual('OBS  save=asserterror log=0 testrow=No rows=3 len=9 last={Dialog:boom} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fine_Var_Used_Clean()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Log Ok";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        
        ClearLastError();
        Ok := Q.SaveAsCsv(Out); S := State(Format(Ok), TempBlob);
        Assert.AreEqual('OBS  save=Yes log=1 testrow=No rows=3 len=27 last={:} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fine_Var_Used_Uncommitted()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Log Ok";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Own.Id := 99; Own.Insert();
        ClearLastError();
        Ok := Q.SaveAsCsv(Out); S := State(Format(Ok), TempBlob);
        Assert.AreEqual('OBS  save=Yes log=1 testrow=Yes rows=4 len=32 last={:} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fine_Var_Dropped_Clean()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Log Ok";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        
        ClearLastError();
        Q.SaveAsCsv(Out); S := State('dropped', TempBlob);
        Assert.AreEqual('OBS  save=dropped log=1 testrow=No rows=3 len=27 last={:} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fine_Var_Dropped_Uncommitted()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Log Ok";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Own.Id := 99; Own.Insert();
        ClearLastError();
        Q.SaveAsCsv(Out); S := State('dropped', TempBlob);
        Assert.AreEqual('OBS  save=dropped log=1 testrow=Yes rows=4 len=32 last={:} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fine_Static_Used_Clean()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        
        ClearLastError();
        Ok := Query.SaveAsCsv(Query::"VTQ Log Ok", Out); S := State(Format(Ok), TempBlob);
        Assert.AreEqual('OBS  save=Yes log=1 testrow=No rows=3 len=27 last={:} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fine_Static_Used_Uncommitted()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Own.Id := 99; Own.Insert();
        ClearLastError();
        Ok := Query.SaveAsCsv(Query::"VTQ Log Ok", Out); S := State(Format(Ok), TempBlob);
        Assert.AreEqual('OBS  save=Yes log=1 testrow=Yes rows=4 len=32 last={:} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fine_Static_Dropped_Clean()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        
        ClearLastError();
        Query.SaveAsCsv(Query::"VTQ Log Ok", Out); S := State('dropped', TempBlob);
        Assert.AreEqual('OBS  save=dropped log=1 testrow=No rows=3 len=27 last={:} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Fine_Static_Dropped_Uncommitted()
    var
        Own: Record "VTQ Change Row";
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Own.Id := 99; Own.Insert();
        ClearLastError();
        Query.SaveAsCsv(Query::"VTQ Log Ok", Out); S := State('dropped', TempBlob);
        Assert.AreEqual('OBS  save=dropped log=1 testrow=Yes rows=4 len=32 last={:} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

}
