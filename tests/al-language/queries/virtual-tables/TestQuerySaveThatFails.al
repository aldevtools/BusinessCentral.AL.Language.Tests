// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: what an open query holds after a save that its OnBeforeOpen error ends, and after a save as CSV with format 0.
// Probe: every value was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

codeunit 61897 "Query Save That Fails"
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

    [TryFunction]
    local procedure R(var Q: Query "VTQ Switching")
    begin
        Got := Q.Read();
    end;

    [TryFunction]
    local procedure V(var Q: Query "VTQ Switching")
    begin
        Val := Q.Id;
    end;

    [TryFunction]
    local procedure O(var Q: Query "VTQ Switching")
    begin
        Got := Q.Open();
    end;

    [TryFunction]
    local procedure SaveZeroDropped(var Q: Query "VTQ Switching"; var Out: OutStream)
    begin
        Q.SaveAsCsv(Out, 0);
    end;

    local procedure Rd(var Q: Query "VTQ Switching"): Text
    begin
        ClearLastError();
        if R(Q) then
            exit(' read=' + Format(Got));
        exit(' read=' + H.Err());
    end;

    local procedure Col(var Q: Query "VTQ Switching"): Text
    begin
        ClearLastError();
        if V(Q) then
            exit(' col=' + Format(Val));
        exit(' col=' + H.Err());
    end;

    local procedure Opn(var Q: Query "VTQ Switching"): Text
    begin
        ClearLastError();
        if O(Q) then
            exit(' open=' + Format(Got));
        exit(' open=' + H.Err());
    end;

    [Test]
    procedure ErrUsed_BeforeRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{Dialog:boom} runs=2 len=9 read=Yes col=1 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsed_BeforeRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{Dialog:boom} runs=2 len=9 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsed_BeforeRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{Dialog:boom} runs=2 len=9 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsed_AfterRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{Dialog:boom} runs=2 len=9 read=Yes col=2 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsed_AfterRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{Dialog:boom} runs=2 len=9 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsed_AfterRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{Dialog:boom} runs=2 len=9 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssert_BeforeRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, false);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save={Dialog:boom} runs=2 len=9 read=Yes col=1 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssert_BeforeRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, false);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save={Dialog:boom} runs=2 len=9 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssert_BeforeRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, false);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save={Dialog:boom} runs=2 len=9 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssert_AfterRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, false);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save={Dialog:boom} runs=2 len=9 read=Yes col=2 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssert_AfterRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, false);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save={Dialog:boom} runs=2 len=9 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssert_AfterRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, false);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save={Dialog:boom} runs=2 len=9 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsedFilter_BeforeRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, true);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{Dialog:boom} runs=2 len=9 read={Query:META} col={QueryNoDataSet:NOROW} read={Query:META} open=Yes read=Yes col=2 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsedFilter_BeforeRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, true);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{Dialog:boom} runs=2 len=9 open=Yes read=Yes col=2 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsedFilter_BeforeRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, true);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{Dialog:boom} runs=2 len=9 read={Query:META} col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsedFilter_AfterRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, true);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{Dialog:boom} runs=2 len=9 read={Query:META} col={QueryNoDataSet:NOROW} read={Query:META} open=Yes read=Yes col=2 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsedFilter_AfterRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, true);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{Dialog:boom} runs=2 len=9 open=Yes read=Yes col=2 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrUsedFilter_AfterRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, true);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{Dialog:boom} runs=2 len=9 read={Query:META} col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssertFilter_BeforeRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, true);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save={Dialog:boom} runs=2 len=9 read={Query:META} col={QueryNoDataSet:NOROW} read={Query:META} open=Yes read=Yes col=2 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssertFilter_BeforeRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, true);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save={Dialog:boom} runs=2 len=9 open=Yes read=Yes col=2 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssertFilter_BeforeRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, true);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save={Dialog:boom} runs=2 len=9 read={Query:META} col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssertFilter_AfterRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, true);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save={Dialog:boom} runs=2 len=9 read={Query:META} col={QueryNoDataSet:NOROW} read={Query:META} open=Yes read=Yes col=2 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssertFilter_AfterRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, true);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save={Dialog:boom} runs=2 len=9 open=Yes read=Yes col=2 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ErrAssertFilter_AfterRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, true);
        ClearLastError(); asserterror Q.SaveAsCsv(Out); S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save={Dialog:boom} runs=2 len=9 read={Query:META} col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Used_BeforeRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{:} runs=1 len=0 read=Yes col=1 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Used_BeforeRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{:} runs=1 len=0 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Used_BeforeRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{:} runs=1 len=0 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Used_AfterRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{:} runs=1 len=0 read=Yes col=2 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Used_AfterRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{:} runs=1 len=0 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Used_AfterRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{:} runs=1 len=0 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Dropped_BeforeRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(false, false);
        ClearLastError(); if SaveZeroDropped(Q, Out) then S += ' save=ran' else S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save={QuerySaveAs:CSVARG} runs=1 len=0 read=Yes col=1 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Dropped_BeforeRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(false, false);
        ClearLastError(); if SaveZeroDropped(Q, Out) then S += ' save=ran' else S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save={QuerySaveAs:CSVARG} runs=1 len=0 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Dropped_BeforeRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(false, false);
        ClearLastError(); if SaveZeroDropped(Q, Out) then S += ' save=ran' else S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save={QuerySaveAs:CSVARG} runs=1 len=0 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Dropped_AfterRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(false, false);
        ClearLastError(); if SaveZeroDropped(Q, Out) then S += ' save=ran' else S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save={QuerySaveAs:CSVARG} runs=1 len=0 read=Yes col=2 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Dropped_AfterRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(false, false);
        ClearLastError(); if SaveZeroDropped(Q, Out) then S += ' save=ran' else S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save={QuerySaveAs:CSVARG} runs=1 len=0 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Zero_Dropped_AfterRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(false, false);
        ClearLastError(); if SaveZeroDropped(Q, Out) then S += ' save=ran' else S += ' save=' + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save={QuerySaveAs:CSVARG} runs=1 len=0 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ZeroErrUsed_BeforeRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{:} runs=1 len=0 read=Yes col=1 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ZeroErrUsed_BeforeRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{:} runs=1 len=0 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ZeroErrUsed_BeforeRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=No{:} runs=1 len=0 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ZeroErrUsed_AfterRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{:} runs=1 len=0 read=Yes col=2 read=Yes open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ZeroErrUsed_AfterRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{:} runs=1 len=0 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure ZeroErrUsed_AfterRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(true, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out, 0); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=No{:} runs=1 len=0 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Good_Used_BeforeRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=Yes{:} runs=2 len=27 read=No col={QueryNoDataSet:NOROW} read=No open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Good_Used_BeforeRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=Yes{:} runs=2 len=27 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Good_Used_BeforeRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  save=Yes{:} runs=2 len=27 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Good_Used_AfterRead_Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Rd(Q); S += Col(Q); S += Rd(Q); S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=Yes{:} runs=2 len=27 read=No col={QueryNoDataSet:NOROW} read=No open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Good_Used_AfterRead_Open()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        S += Opn(Q); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=Yes{:} runs=2 len=27 open=Yes read=Yes col=1 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Good_Used_AfterRead_CloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Switching";
        S: Text;
        Ok: Boolean;
    begin
        H.Rows();
        Sw.Reset();
        TempBlob.CreateOutStream(Out);
        Q.Open();
        S += Rd(Q);
        Sw.SetFail(false, false);
        ClearLastError(); Ok := Q.SaveAsCsv(Out); S += ' save=' + Format(Ok) + H.Err();
        S += ' runs=' + Format(Sw.Count()) + ' len=' + Format(TempBlob.Length());
        Sw.SetFail(false, false);
        Q.Close(); S += Rd(Q); S += Col(Q);
        Assert.AreEqual('OBS  read=Yes save=Yes{:} runs=2 len=27 read=No col={QueryNoDataSet:NOROW} END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

}
