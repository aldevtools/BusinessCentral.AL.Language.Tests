// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: every query over the Field table is refused: Count, TopNumberOfRows, a trigger, a join.
// Probe: every value was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

codeunit 61900 "Query Over Field Shapes"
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
    local procedure TPlainUsed(var S: Text)
    var
        Q: Query "VTQ Field Plain";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Got := Q.Open();
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure Plain_Used()
    var
        S: Text;
    begin
        H.Rows();
        if not TPlainUsed(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [TryFunction]
    local procedure TPlainDropped(var S: Text)
    var
        Q: Query "VTQ Field Plain";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Q.Open(); Got := true;
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure Plain_Dropped()
    var
        S: Text;
    begin
        H.Rows();
        if not TPlainDropped(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [Test]
    procedure Plain_Save()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Ok: Boolean;
        Q: Query "VTQ Field Plain";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Ok := Q.SaveAsCsv(Out);
        Assert.AreEqual('OBS save=No {DB:Ok:VIRTUAL} len=4 content=No/ END', StrSubstNo('OBS save=%1 %2 len=%3 content=%4 END', Ok, H.Err(), TempBlob.Length(), CopyStr(H.Content(TempBlob), 1, 80)), 'what BC did');
    end;

    [TryFunction]
    local procedure TCountUsed(var S: Text)
    var
        Q: Query "VTQ Field Count";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Got := Q.Open();
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.Cnt) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure Count_Used()
    var
        S: Text;
    begin
        H.Rows();
        if not TCountUsed(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [TryFunction]
    local procedure TCountDropped(var S: Text)
    var
        Q: Query "VTQ Field Count";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Q.Open(); Got := true;
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.Cnt) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure Count_Dropped()
    var
        S: Text;
    begin
        H.Rows();
        if not TCountDropped(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [Test]
    procedure Count_Save()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Ok: Boolean;
        Q: Query "VTQ Field Count";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Ok := Q.SaveAsCsv(Out);
        Assert.AreEqual('OBS save=No {DB:Ok:VIRTUAL} len=5 content=Cnt/ END', StrSubstNo('OBS save=%1 %2 len=%3 content=%4 END', Ok, H.Err(), TempBlob.Length(), CopyStr(H.Content(TempBlob), 1, 80)), 'what BC did');
    end;

    [TryFunction]
    local procedure TTopPropUsed(var S: Text)
    var
        Q: Query "VTQ Field Top Prop";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Got := Q.Open();
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure TopProp_Used()
    var
        S: Text;
    begin
        H.Rows();
        if not TTopPropUsed(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [TryFunction]
    local procedure TTopPropDropped(var S: Text)
    var
        Q: Query "VTQ Field Top Prop";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Q.Open(); Got := true;
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure TopProp_Dropped()
    var
        S: Text;
    begin
        H.Rows();
        if not TTopPropDropped(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [Test]
    procedure TopProp_Save()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Ok: Boolean;
        Q: Query "VTQ Field Top Prop";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Ok := Q.SaveAsCsv(Out);
        Assert.AreEqual('OBS save=No {DB:Ok:VIRTUAL} len=4 content=No/ END', StrSubstNo('OBS save=%1 %2 len=%3 content=%4 END', Ok, H.Err(), TempBlob.Length(), CopyStr(H.Content(TempBlob), 1, 80)), 'what BC did');
    end;

    [TryFunction]
    local procedure TTopCallUsed(var S: Text)
    var
        Q: Query "VTQ Field Plain";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Q.TopNumberOfRows(2); Got := Q.Open();
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure TopCall_Used()
    var
        S: Text;
    begin
        H.Rows();
        if not TTopCallUsed(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [TryFunction]
    local procedure TTopCallDropped(var S: Text)
    var
        Q: Query "VTQ Field Plain";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Q.TopNumberOfRows(2); Q.Open(); Got := true;
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure TopCall_Dropped()
    var
        S: Text;
    begin
        H.Rows();
        if not TTopCallDropped(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [Test]
    procedure TopCall_Save()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Ok: Boolean;
        Q: Query "VTQ Field Plain";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Q.TopNumberOfRows(2); Ok := Q.SaveAsCsv(Out);
        Assert.AreEqual('OBS save=No {DB:Ok:VIRTUAL} len=4 content=No/ END', StrSubstNo('OBS save=%1 %2 len=%3 content=%4 END', Ok, H.Err(), TempBlob.Length(), CopyStr(H.Content(TempBlob), 1, 80)), 'what BC did');
    end;

    [TryFunction]
    local procedure TTrgFilterUsed(var S: Text)
    var
        Q: Query "VTQ Field Trg Filter";
        N: Integer;
    begin
        Got := Q.Open();
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure TrgFilter_Used()
    var
        S: Text;
    begin
        H.Rows();
        if not TTrgFilterUsed(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [TryFunction]
    local procedure TTrgFilterDropped(var S: Text)
    var
        Q: Query "VTQ Field Trg Filter";
        N: Integer;
    begin
        Q.Open(); Got := true;
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure TrgFilter_Dropped()
    var
        S: Text;
    begin
        H.Rows();
        if not TTrgFilterDropped(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [Test]
    procedure TrgFilter_Save()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Ok: Boolean;
        Q: Query "VTQ Field Trg Filter";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Ok := Q.SaveAsCsv(Out);
        Assert.AreEqual('OBS save=No {DB:Ok:VIRTUAL} len=4 content=No/ END', StrSubstNo('OBS save=%1 %2 len=%3 content=%4 END', Ok, H.Err(), TempBlob.Length(), CopyStr(H.Content(TempBlob), 1, 80)), 'what BC did');
    end;

    [TryFunction]
    local procedure TTrgEmptyUsed(var S: Text)
    var
        Q: Query "VTQ Field Trg Empty";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Got := Q.Open();
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure TrgEmpty_Used()
    var
        S: Text;
    begin
        H.Rows();
        if not TTrgEmptyUsed(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [TryFunction]
    local procedure TTrgEmptyDropped(var S: Text)
    var
        Q: Query "VTQ Field Trg Empty";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Q.Open(); Got := true;
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure TrgEmpty_Dropped()
    var
        S: Text;
    begin
        H.Rows();
        if not TTrgEmptyDropped(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [Test]
    procedure TrgEmpty_Save()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Ok: Boolean;
        Q: Query "VTQ Field Trg Empty";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Ok := Q.SaveAsCsv(Out);
        Assert.AreEqual('OBS save=No {DB:Ok:VIRTUAL} len=4 content=No/ END', StrSubstNo('OBS save=%1 %2 len=%3 content=%4 END', Ok, H.Err(), TempBlob.Length(), CopyStr(H.Content(TempBlob), 1, 80)), 'what BC did');
    end;

    [TryFunction]
    local procedure TJoinedUsed(var S: Text)
    var
        Q: Query "VTQ Field Joined";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Got := Q.Open();
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure Joined_Used()
    var
        S: Text;
    begin
        H.Rows();
        if not TJoinedUsed(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [TryFunction]
    local procedure TJoinedDropped(var S: Text)
    var
        Q: Query "VTQ Field Joined";
        N: Integer;
    begin
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Q.Open(); Got := true;
        S += ' open=' + Format(Got) + ' rows=';
        while (N < 8) and Q.Read() do begin
            S += Format(Q.No) + ',';
            N += 1;
        end;
        Q.Close();
    end;

    [Test]
    procedure Joined_Dropped()
    var
        S: Text;
    begin
        H.Rows();
        if not TJoinedDropped(S) then
            S += ' raised=' + H.Err();
        Assert.AreEqual('OBS  raised={DB:Ok:VIRTUAL} last={DB:Ok:VIRTUAL} END', StrSubstNo('OBS %1 last=%2 END', S, H.Err()), 'what BC did');
    end;

    [Test]
    procedure Joined_Save()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        Ok: Boolean;
        Q: Query "VTQ Field Joined";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Q.SetRange(TableNo, Database::"VTQ Change Row"); Ok := Q.SaveAsCsv(Out);
        Assert.AreEqual('OBS save=No {DB:Ok:VIRTUAL} len=7 content=Id,No/ END', StrSubstNo('OBS save=%1 %2 len=%3 content=%4 END', Ok, H.Err(), TempBlob.Length(), CopyStr(H.Content(TempBlob), 1, 80)), 'what BC did');
    end;

}
