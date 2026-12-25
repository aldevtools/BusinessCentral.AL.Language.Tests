// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: SetRange, SetFilter or TopNumberOfRows on an open query makes Read raise, also after Close.
//        Open clears that, and so does Clear. A change on a query that is not open leaves Read false.
// Probe: every value was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

codeunit 61896 "Query Change Then Close"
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
    local procedure RP(var Q: Query "VTQ Plain")
    begin
        Got := Q.Read();
    end;

    local procedure RdP(var Q: Query "VTQ Plain"): Text
    begin
        ClearLastError();
        if RP(Q) then begin
            if Got then exit('Yes' + Format(Q.Id) + ' ');
            exit('No ');
        end;
        exit(H.Err() + ' ');
    end;

    [Test]
    procedure P_SetRange_OpenChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.SetRange(Id, 2); Q.Close(); S += RdP(Q);
        Assert.AreEqual('OBS {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetRange_OpenReadChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetRange(Id, 2); Q.Close(); S += RdP(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 {Query:META} {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetRange_OpenReadChangeCloseOpenRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetRange(Id, 2); Q.Close(); Q.Open(); S += RdP(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 Yes2 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetRange_OpenReadChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetRange(Id, 2); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetRange_ChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(Id, 2); S += RdP(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetRange_OpenCloseChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.Close(); Q.SetRange(Id, 2); S += RdP(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetRange_OpenReadChangeCloseCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetRange(Id, 2); Q.Close(); Q.Close(); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetRange_OpenReadChangeClearRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetRange(Id, 2); Clear(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetFilter_OpenChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.SetFilter(Id, '>1'); Q.Close(); S += RdP(Q);
        Assert.AreEqual('OBS {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetFilter_OpenReadChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetFilter(Id, '>1'); Q.Close(); S += RdP(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 {Query:META} {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetFilter_OpenReadChangeCloseOpenRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetFilter(Id, '>1'); Q.Close(); Q.Open(); S += RdP(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 Yes2 Yes3  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetFilter_OpenReadChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetFilter(Id, '>1'); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetFilter_ChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetFilter(Id, '>1'); S += RdP(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetFilter_OpenCloseChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.Close(); Q.SetFilter(Id, '>1'); S += RdP(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetFilter_OpenReadChangeCloseCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetFilter(Id, '>1'); Q.Close(); Q.Close(); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_SetFilter_OpenReadChangeClearRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SetFilter(Id, '>1'); Clear(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Top_OpenChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.TopNumberOfRows(2); Q.Close(); S += RdP(Q);
        Assert.AreEqual('OBS {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Top_OpenReadChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.TopNumberOfRows(2); Q.Close(); S += RdP(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 {Query:META} {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Top_OpenReadChangeCloseOpenRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.TopNumberOfRows(2); Q.Close(); Q.Open(); S += RdP(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 Yes1 Yes2  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Top_OpenReadChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.TopNumberOfRows(2); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Top_ChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.TopNumberOfRows(2); S += RdP(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Top_OpenCloseChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.Close(); Q.TopNumberOfRows(2); S += RdP(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Top_OpenReadChangeCloseCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.TopNumberOfRows(2); Q.Close(); Q.Close(); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Top_OpenReadChangeClearRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.TopNumberOfRows(2); Clear(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_None_OpenReadCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.Close(); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Save_OpenReadSaveCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SaveAsCsv(Out); Q.Close(); S += RdP(Q); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 No No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Save_OpenSaveCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.SaveAsCsv(Out); Q.Close(); S += RdP(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Save_OpenReadSaveCloseOpenRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SaveAsCsv(Out); Q.Close(); Q.Open(); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 Yes1  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Save_SaveRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SaveAsCsv(Out); S += RdP(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure P_Save_OpenReadSaveCloseCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Plain";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdP(Q); Q.SaveAsCsv(Out); Q.Close(); Q.Close(); S += RdP(Q);
        Assert.AreEqual('OBS Yes1 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [TryFunction]
    local procedure RT(var Q: Query "VTQ Trg Filter")
    begin
        Got := Q.Read();
    end;

    local procedure RdT(var Q: Query "VTQ Trg Filter"): Text
    begin
        ClearLastError();
        if RT(Q) then begin
            if Got then exit('Yes' + Format(Q.Id) + ' ');
            exit('No ');
        end;
        exit(H.Err() + ' ');
    end;

    [Test]
    procedure T_SetRange_OpenChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.SetRange(Id, 2); Q.Close(); S += RdT(Q);
        Assert.AreEqual('OBS {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetRange_OpenReadChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetRange(Id, 2); Q.Close(); S += RdT(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META} {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetRange_OpenReadChangeCloseOpenRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetRange(Id, 2); Q.Close(); Q.Open(); S += RdT(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 Yes2 Yes3  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetRange_OpenReadChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetRange(Id, 2); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetRange_ChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(Id, 2); S += RdT(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetRange_OpenCloseChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.Close(); Q.SetRange(Id, 2); S += RdT(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetRange_OpenReadChangeCloseCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetRange(Id, 2); Q.Close(); Q.Close(); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetRange_OpenReadChangeClearRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetRange(Id, 2); Clear(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetFilter_OpenChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.SetFilter(Id, '>1'); Q.Close(); S += RdT(Q);
        Assert.AreEqual('OBS {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetFilter_OpenReadChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetFilter(Id, '>1'); Q.Close(); S += RdT(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META} {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetFilter_OpenReadChangeCloseOpenRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetFilter(Id, '>1'); Q.Close(); Q.Open(); S += RdT(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 Yes2 Yes3  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetFilter_OpenReadChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetFilter(Id, '>1'); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetFilter_ChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetFilter(Id, '>1'); S += RdT(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetFilter_OpenCloseChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.Close(); Q.SetFilter(Id, '>1'); S += RdT(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetFilter_OpenReadChangeCloseCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetFilter(Id, '>1'); Q.Close(); Q.Close(); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_SetFilter_OpenReadChangeClearRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SetFilter(Id, '>1'); Clear(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Top_OpenChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.TopNumberOfRows(2); Q.Close(); S += RdT(Q);
        Assert.AreEqual('OBS {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Top_OpenReadChangeCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.TopNumberOfRows(2); Q.Close(); S += RdT(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META} {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Top_OpenReadChangeCloseOpenRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.TopNumberOfRows(2); Q.Close(); Q.Open(); S += RdT(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 Yes2 Yes3  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Top_OpenReadChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.TopNumberOfRows(2); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Top_ChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.TopNumberOfRows(2); S += RdT(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Top_OpenCloseChangeRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.Close(); Q.TopNumberOfRows(2); S += RdT(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Top_OpenReadChangeCloseCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.TopNumberOfRows(2); Q.Close(); Q.Close(); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Top_OpenReadChangeClearRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.TopNumberOfRows(2); Clear(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_None_OpenReadCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.Close(); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Save_OpenReadSaveCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SaveAsCsv(Out); Q.Close(); S += RdT(Q); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META} {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Save_OpenSaveCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); Q.SaveAsCsv(Out); Q.Close(); S += RdT(Q);
        Assert.AreEqual('OBS {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Save_OpenReadSaveCloseOpenRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SaveAsCsv(Out); Q.Close(); Q.Open(); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 Yes2  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Save_SaveRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SaveAsCsv(Out); S += RdT(Q);
        Assert.AreEqual('OBS No  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure T_Save_OpenReadSaveCloseCloseRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Q: Query "VTQ Trg Filter";
        S: Text;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.Open(); S += RdT(Q); Q.SaveAsCsv(Out); Q.Close(); Q.Close(); S += RdT(Q);
        Assert.AreEqual('OBS Yes2 {Query:META}  END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

}
