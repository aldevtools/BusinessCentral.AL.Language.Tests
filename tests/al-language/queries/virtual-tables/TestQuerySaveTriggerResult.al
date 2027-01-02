// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-open-method
// Scope: in-scope
// Facts: TopNumberOfRows set in OnBeforeOpen, and the file of a save that the trigger error ends.
// Probe: every value was first measured on a local BC 28.5 service tier; other BC versions are checked by CI.

codeunit 61901 "Query Save Trigger Result"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        H: Codeunit "VTQ Change Helper";
        Opened: Boolean;
        Got: Boolean;
        Val: Integer;

    // The text of the XML file up to the end of its schema; the helper puts a '/' after each line.
    local procedure XmlSchema(): Text
    begin
        exit(
            '<?xml version="1.0" standalone="yes"?>/<DataSet>/' +
            '  <xs:schema id="NewDataSet" xmlns="" xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:msdata="urn:schemas-microsoft-com:xml-msdata">/' +
            '    <xs:element name="NewDataSet" msdata:IsDataSet="true" msdata:MainDataTable="Result" msdata:Locale="">/' +
            '      <xs:complexType>/' +
            '        <xs:choice minOccurs="0" maxOccurs="unbounded">/' +
            '          <xs:element name="Result" msdata:Locale="">/' +
            '            <xs:complexType>/' +
            '              <xs:sequence>/' +
            '                <xs:element name="Id" type="xs:int" minOccurs="0" />/' +
            '                <xs:element name="Name" type="xs:string" minOccurs="0" />/' +
            '              </xs:sequence>/' +
            '            </xs:complexType>/' +
            '          </xs:element>/' +
            '        </xs:choice>/' +
            '      </xs:complexType>/' +
            '    </xs:element>/' +
            '  </xs:schema>/');
    end;

    local procedure XmlOfOneRow(): Text
    begin
        exit(XmlSchema() + '  <Result>/    <Id>1</Id>/    <Name>N1</Name>/  </Result>/</DataSet>/');
    end;

    local procedure XmlOfNoRow(): Text
    begin
        exit(XmlSchema() + '</DataSet>/');
    end;

    [Test]
    procedure Top_Var_Csv()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Trg Top";
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Q.SaveAsCsv(Out); S := Format(Ok);
        Assert.AreEqual('OBS Yes {:} len=15 content=Id,Name/1,N1/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Top_Var_Xml()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Trg Top";
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Q.SaveAsXml(Out); S := Format(Ok);
        Assert.AreEqual('OBS Yes {:} len=877 content=' + XmlOfOneRow() + ' END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Top_Var_Json()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Trg Top";
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Q.SaveAsJson(Out); S := Format(Ok);
        Assert.AreEqual('OBS Yes {:} len=22 content=[{"Id":1,"Name":"N1"}]/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Top_Static_Csv()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Query.SaveAsCsv(Query::"VTQ Trg Top", Out); S := Format(Ok);
        Assert.AreEqual('OBS Yes {:} len=15 content=Id,Name/1,N1/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Top_Static_Xml()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Query.SaveAsXml(Query::"VTQ Trg Top", Out); S := Format(Ok);
        Assert.AreEqual('OBS Yes {:} len=877 content=' + XmlOfOneRow() + ' END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Top_Static_Json()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Query.SaveAsJson(Query::"VTQ Trg Top", Out); S := Format(Ok);
        Assert.AreEqual('OBS Yes {:} len=22 content=[{"Id":1,"Name":"N1"}]/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Top_VarTop2Before_Csv()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Trg Top";
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        Q.TopNumberOfRows(2);
        Ok := Q.SaveAsCsv(Out); S := Format(Ok);
        Assert.AreEqual('OBS Yes {:} len=15 content=Id,Name/1,N1/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Top_VarTop0Before_Csv()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Trg Top";
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        Q.TopNumberOfRows(0);
        Ok := Q.SaveAsCsv(Out); S := Format(Ok);
        Assert.AreEqual('OBS Yes {:} len=15 content=Id,Name/1,N1/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Top_OpenRead()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Trg Top";
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        Q.Open();
        while Q.Read() do S += Format(Q.Id) + ',';
        Assert.AreEqual('OBS 1, {:} len=0 content= END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Top_OpenTop2Read()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Trg Top";
    begin
        H.Rows();
        
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        Q.TopNumberOfRows(2); Q.Open();
        while Q.Read() do S += Format(Q.Id) + ',';
        Assert.AreEqual('OBS 1, {:} len=0 content= END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_VarUsed_Csv()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Result Failing";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Q.SaveAsCsv(Out); S := Format(Ok);
        Assert.AreEqual('OBS No {Dialog:boom} len=9 content=Id,Name/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_StaticUsed_Csv()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Query.SaveAsCsv(Query::"VTQ Result Failing", Out); S := Format(Ok);
        Assert.AreEqual('OBS No {Dialog:boom} len=9 content=Id,Name/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_VarAssert_Csv()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Result Failing";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        asserterror Q.SaveAsCsv(Out); S := 'asserterror';
        Assert.AreEqual('OBS asserterror {Dialog:boom} len=9 content=Id,Name/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_StaticAssert_Csv()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        asserterror Query.SaveAsCsv(Query::"VTQ Result Failing", Out); S := 'asserterror';
        Assert.AreEqual('OBS asserterror {Dialog:boom} len=9 content=Id,Name/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_VarUsed_Xml()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Result Failing";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Q.SaveAsXml(Out); S := Format(Ok);
        Assert.AreEqual('OBS No {Dialog:boom} len=815 content=' + XmlOfNoRow() + ' END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_StaticUsed_Xml()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Query.SaveAsXml(Query::"VTQ Result Failing", Out); S := Format(Ok);
        Assert.AreEqual('OBS No {Dialog:boom} len=815 content=' + XmlOfNoRow() + ' END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_VarAssert_Xml()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Result Failing";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        asserterror Q.SaveAsXml(Out); S := 'asserterror';
        Assert.AreEqual('OBS asserterror {Dialog:boom} len=815 content=' + XmlOfNoRow() + ' END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_StaticAssert_Xml()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        asserterror Query.SaveAsXml(Query::"VTQ Result Failing", Out); S := 'asserterror';
        Assert.AreEqual('OBS asserterror {Dialog:boom} len=815 content=' + XmlOfNoRow() + ' END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_VarUsed_Json()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Result Failing";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Q.SaveAsJson(Out); S := Format(Ok);
        Assert.AreEqual('OBS No {Dialog:boom} len=1 content=[/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_StaticUsed_Json()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        Ok := Query.SaveAsJson(Query::"VTQ Result Failing", Out); S := Format(Ok);
        Assert.AreEqual('OBS No {Dialog:boom} len=1 content=[/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_VarAssert_Json()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        Q: Query "VTQ Result Failing";
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        asserterror Q.SaveAsJson(Out); S := 'asserterror';
        Assert.AreEqual('OBS asserterror {Dialog:boom} len=1 content=[/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

    [Test]
    procedure Err_StaticAssert_Json()
    var
        TempBlob: Codeunit "Temp Blob";
        Out: OutStream;
        S: Text;
        Ok: Boolean;
        
    begin
        H.Rows();
        TempBlob.CreateOutStream(Out);
        ClearLastError();
        
        asserterror Query.SaveAsJson(Query::"VTQ Result Failing", Out); S := 'asserterror';
        Assert.AreEqual('OBS asserterror {Dialog:boom} len=1 content=[/ END', StrSubstNo('OBS %1 %2 len=%3 content=%4 END', S, H.Err(), TempBlob.Length(), H.Content(TempBlob)), 'what BC did');
    end;

}
