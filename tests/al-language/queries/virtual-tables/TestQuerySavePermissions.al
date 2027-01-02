// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: Query.Open and saves without Read on the table (Mock.Set, which adds All Objects and so keeps Execute). Under
//        SetExactPermissionSet with tabledata only, on a query not used before in the session: with an OnBeforeOpen
//        trigger, Query.Open raises DB:ExecuteObjDenied; without one, Open passes and Read raises it. Every save writes
//        a file with the header or schema and no row, and answers false.
// Probe: every value was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

codeunit 61898 "Query Save Permissions"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Assert: Codeunit Assert;
        H: Codeunit "VTQ Change Helper";
        Sw: Codeunit "VTQ Perm Count";
        Opened: Boolean;
        Got: Boolean;
        Val: Integer;

    // The XML of a query with the one column Id that holds no row.
    local procedure NoRowsXml(): Text
    begin
        exit(
            '<?xml version="1.0" standalone="yes"?>/<DataSet>/  ' +
            '<xs:schema id="NewDataSet" xmlns="" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:msdata="urn:schemas-microsoft-com:xml-msdata">/  ' +
            '  <xs:element name="NewDataSet" msdata:IsDataSet="true" msdata:MainDataTable="Result" msdata:Locale="">/  ' +
            '    <xs:complexType>/  ' +
            '      <xs:choice minOccurs="0" maxOccurs="unbounded">/  ' +
            '        <xs:element name="Result" msdata:Locale="">/  ' +
            '          <xs:complexType>/  ' +
            '            <xs:sequence>/  ' +
            '              <xs:element name="Id" type="xs:int" minOccurs="0" />/  ' +
            '            </xs:sequence>/  ' +
            '          </xs:complexType>/  ' +
            '        </xs:element>/  ' +
            '      </xs:choice>/  ' +
            '    </xs:complexType>/  ' +
            '  </xs:element>/  ' +
            '</xs:schema>/</DataSet>/');
    end;

    [TryFunction]
    local procedure OwnOpenD(var Out: OutStream)
    var Q: Query "VTQ Own Trg";
    begin
        Q.Open();
    end;

    [TryFunction]
    local procedure OwnOpenU(var Out: OutStream)
    var Q: Query "VTQ Own Trg";
    begin
        Got := Q.Open();
    end;

    [TryFunction]
    local procedure OwnSaveD(var Out: OutStream)
    var Q: Query "VTQ Own Trg";
    begin
        Q.SaveAsCsv(Out);
    end;

    [TryFunction]
    local procedure OwnSaveU(var Out: OutStream)
    var Q: Query "VTQ Own Trg";
    begin
        Got := Q.SaveAsCsv(Out);
    end;

    [TryFunction]
    local procedure OwnStatD(var Out: OutStream)
    
    begin
        Query.SaveAsCsv(Query::"VTQ Own Trg", Out);
    end;

    [TryFunction]
    local procedure OwnStatU(var Out: OutStream)
    
    begin
        Got := Query.SaveAsCsv(Query::"VTQ Own Trg", Out);
    end;

    local procedure DoOwnOpenD(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if OwnOpenD(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' OpenD=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoOwnOpenU(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if OwnOpenU(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' OpenU=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoOwnSaveD(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if OwnSaveD(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' SaveD=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoOwnSaveU(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if OwnSaveU(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' SaveU=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoOwnStatD(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if OwnStatD(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' StatD=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoOwnStatU(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if OwnStatU(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' StatU=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    [TryFunction]
    local procedure VirtTrgOpenD(var Out: OutStream)
    var Q: Query "VTQ Virt Trg";
    begin
        Q.Open();
    end;

    [TryFunction]
    local procedure VirtTrgOpenU(var Out: OutStream)
    var Q: Query "VTQ Virt Trg";
    begin
        Got := Q.Open();
    end;

    [TryFunction]
    local procedure VirtTrgSaveD(var Out: OutStream)
    var Q: Query "VTQ Virt Trg";
    begin
        Q.SaveAsCsv(Out);
    end;

    [TryFunction]
    local procedure VirtTrgSaveU(var Out: OutStream)
    var Q: Query "VTQ Virt Trg";
    begin
        Got := Q.SaveAsCsv(Out);
    end;

    [TryFunction]
    local procedure VirtTrgStatD(var Out: OutStream)
    
    begin
        Query.SaveAsCsv(Query::"VTQ Virt Trg", Out);
    end;

    [TryFunction]
    local procedure VirtTrgStatU(var Out: OutStream)
    
    begin
        Got := Query.SaveAsCsv(Query::"VTQ Virt Trg", Out);
    end;

    local procedure DoVirtTrgOpenD(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtTrgOpenD(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' OpenD=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtTrgOpenU(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtTrgOpenU(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' OpenU=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtTrgSaveD(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtTrgSaveD(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' SaveD=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtTrgSaveU(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtTrgSaveU(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' SaveU=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtTrgStatD(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtTrgStatD(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' StatD=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtTrgStatU(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtTrgStatU(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' StatU=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    [TryFunction]
    local procedure VirtOpenD(var Out: OutStream)
    var Q: Query "VTQ Virt";
    begin
        Q.Open();
    end;

    [TryFunction]
    local procedure VirtOpenU(var Out: OutStream)
    var Q: Query "VTQ Virt";
    begin
        Got := Q.Open();
    end;

    [TryFunction]
    local procedure VirtSaveD(var Out: OutStream)
    var Q: Query "VTQ Virt";
    begin
        Q.SaveAsCsv(Out);
    end;

    [TryFunction]
    local procedure VirtSaveU(var Out: OutStream)
    var Q: Query "VTQ Virt";
    begin
        Got := Q.SaveAsCsv(Out);
    end;

    [TryFunction]
    local procedure VirtStatD(var Out: OutStream)
    
    begin
        Query.SaveAsCsv(Query::"VTQ Virt", Out);
    end;

    [TryFunction]
    local procedure VirtStatU(var Out: OutStream)
    
    begin
        Got := Query.SaveAsCsv(Query::"VTQ Virt", Out);
    end;

    local procedure DoVirtOpenD(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtOpenD(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' OpenD=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtOpenU(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtOpenU(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' OpenU=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtSaveD(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtSaveD(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' SaveD=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtSaveU(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtSaveU(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' SaveU=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtStatD(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtStatD(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' StatD=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    local procedure DoVirtStatU(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
    begin
        TempBlob.CreateOutStream(Out);
        Sw.Reset();
        Got := false;
        ClearLastError();
        if VirtStatU(Out) then
            S := 'ran,' + Format(Got)
        else
            S := 'raised,' + H.Err();
        exit(' StatU=' + S + ',last=' + H.Err() + ',runs=' + Format(Sw.Count()) + ',len=' + Format(TempBlob.Length()));
    end;

    [Test]
    procedure Full_Own_Open()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ FULL');
        S += DoOwnOpenD(); S += DoOwnOpenU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  OpenD=ran,No,last={:},runs=1,len=0 OpenU=ran,Yes,last={:},runs=1,len=0 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Full_Own_Save()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ FULL');
        S += DoOwnSaveD(); S += DoOwnSaveU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  SaveD=ran,No,last={:},runs=1,len=27 SaveU=ran,Yes,last={:},runs=1,len=27 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Full_Own_Static()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ FULL');
        S += DoOwnStatD(); S += DoOwnStatU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  StatD=ran,No,last={:},runs=1,len=27 StatU=ran,Yes,last={:},runs=1,len=27 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Full_VirtTrg_Open()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ FULL');
        S += DoVirtTrgOpenD(); S += DoVirtTrgOpenU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  OpenD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=1,len=0 OpenU=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=1,len=0 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Full_VirtTrg_Save()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ FULL');
        S += DoVirtTrgSaveD(); S += DoVirtTrgSaveU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  SaveD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=1,len=4 SaveU=ran,No,last={DB:Ok:VIRTUAL},runs=1,len=4 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Full_VirtTrg_Static()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ FULL');
        S += DoVirtTrgStatD(); S += DoVirtTrgStatU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  StatD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=1,len=4 StatU=ran,No,last={DB:Ok:VIRTUAL},runs=1,len=4 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Full_Virt_Open()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ FULL');
        S += DoVirtOpenD(); S += DoVirtOpenU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  OpenD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=0,len=0 OpenU=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=0,len=0 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Full_Virt_Save()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ FULL');
        S += DoVirtSaveD(); S += DoVirtSaveU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  SaveD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=0,len=4 SaveU=ran,No,last={DB:Ok:VIRTUAL},runs=0,len=4 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure Full_Virt_Static()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ FULL');
        S += DoVirtStatD(); S += DoVirtStatU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  StatD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=0,len=4 StatU=ran,No,last={DB:Ok:VIRTUAL},runs=0,len=4 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    // Each ExactData case has a query object of its own. BC's Execute answer for a query depends on whether the query was
    // used earlier in the session, so a shared object would make the result depend on the order of the tests.
    [Test]
    procedure ExactData_Plain_Open()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Plain Open";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        Q.Open();
        asserterror Got := Q.Read();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('DB:ExecuteObjDenied', GetLastErrorCode(), 'Open passes, Read needs Execute on the query');
    end;

    [Test]
    procedure ExactData_Plain_VarXml()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Plain VarXml";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Q.SaveAsXml(Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual(NoRowsXml(), H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Plain_VarCsv()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Plain VarCsv";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Q.SaveAsCsv(Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual('Id/', H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Plain_VarJson()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Plain VarJson";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Q.SaveAsJson(Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual('[/', H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Plain_StatXml()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Plain StatXml";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Query.SaveAsXml(Query::"VTQ Exact Plain StatXml", Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual(NoRowsXml(), H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Plain_StatCsv()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Plain StatCsv";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Query.SaveAsCsv(Query::"VTQ Exact Plain StatCsv", Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual('Id/', H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Plain_StatJson()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Plain StatJson";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Query.SaveAsJson(Query::"VTQ Exact Plain StatJson", Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual('[/', H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Trg_Open()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Trg Open";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror Q.Open();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('DB:ExecuteObjDenied', GetLastErrorCode(), 'Query.Open needs Execute on the query');
    end;

    [Test]
    procedure ExactData_Trg_VarXml()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Trg VarXml";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Q.SaveAsXml(Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual(NoRowsXml(), H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Trg_VarCsv()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Trg VarCsv";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Q.SaveAsCsv(Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual('Id/', H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Trg_VarJson()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Trg VarJson";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Q.SaveAsJson(Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual('[/', H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Trg_StatXml()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Trg StatXml";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Query.SaveAsXml(Query::"VTQ Exact Trg StatXml", Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual(NoRowsXml(), H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Trg_StatCsv()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Trg StatCsv";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Query.SaveAsCsv(Query::"VTQ Exact Trg StatCsv", Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual('Id/', H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure ExactData_Trg_StatJson()
    var
        Mock: Codeunit "Permissions Mock";
        TempBlob: Codeunit "Temp Blob";
        Q: Query "VTQ Exact Trg StatJson";
        Out: OutStream;
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        Got := false;
        Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('VTQ NOEXEC');
        ClearLastError();
        asserterror begin
            Got := Query.SaveAsJson(Query::"VTQ Exact Trg StatJson", Out);
            Error('ran');
        end;
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'the save must not raise');
        Assert.AreEqual('ran', GetLastErrorText(), 'the save must not raise');
        Assert.IsFalse(Got, 'the save of a query not used before answers false');
        Assert.AreEqual('[/', H.Content(TempBlob), 'the file holds no row');
    end;

    [Test]
    procedure NoRead_Own_Open()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ NOREAD');
        S += DoOwnOpenD(); S += DoOwnOpenU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  OpenD=ran,No,last={:},runs=1,len=0 OpenU=ran,Yes,last={:},runs=1,len=0 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure NoRead_Own_Save()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ NOREAD');
        S += DoOwnSaveD(); S += DoOwnSaveU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  SaveD=raised,{DB:ClientReadDenied:DENIED},last={DB:ClientReadDenied:DENIED},runs=1,len=9 SaveU=ran,No,last={DB:ClientReadDenied:DENIED},runs=1,len=9 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure NoRead_Own_Static()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ NOREAD');
        S += DoOwnStatD(); S += DoOwnStatU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  StatD=raised,{DB:ClientReadDenied:DENIED},last={DB:ClientReadDenied:DENIED},runs=1,len=9 StatU=ran,No,last={DB:ClientReadDenied:DENIED},runs=1,len=9 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure NoRead_VirtTrg_Open()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ NOREAD');
        S += DoVirtTrgOpenD(); S += DoVirtTrgOpenU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  OpenD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=1,len=0 OpenU=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=1,len=0 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure NoRead_VirtTrg_Save()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ NOREAD');
        S += DoVirtTrgSaveD(); S += DoVirtTrgSaveU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  SaveD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=1,len=4 SaveU=ran,No,last={DB:Ok:VIRTUAL},runs=1,len=4 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure NoRead_VirtTrg_Static()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ NOREAD');
        S += DoVirtTrgStatD(); S += DoVirtTrgStatU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  StatD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=1,len=4 StatU=ran,No,last={DB:Ok:VIRTUAL},runs=1,len=4 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure NoRead_Virt_Open()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ NOREAD');
        S += DoVirtOpenD(); S += DoVirtOpenU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  OpenD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=0,len=0 OpenU=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=0,len=0 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure NoRead_Virt_Save()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ NOREAD');
        S += DoVirtSaveD(); S += DoVirtSaveU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  SaveD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=0,len=4 SaveU=ran,No,last={DB:Ok:VIRTUAL},runs=0,len=4 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;

    [Test]
    procedure NoRead_Virt_Static()
    var
        Mock: Codeunit "Permissions Mock";
        S: Text;
    begin
        H.Rows();
        Mock.Start();
        Mock.Set('VTQ NOREAD');
        S += DoVirtStatD(); S += DoVirtStatU();
        Mock.ClearAssignments();
        Mock.Stop();
        Assert.AreEqual('OBS  StatD=raised,{DB:Ok:VIRTUAL},last={DB:Ok:VIRTUAL},runs=0,len=4 StatU=ran,No,last={DB:Ok:VIRTUAL},runs=0,len=4 END', StrSubstNo('OBS %1 END', S), 'what BC did');
    end;
}
