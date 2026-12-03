// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); from xmlport/lt-y-xmlport-props/YXmlPortProps.al: table LT Y Item (75550), xmlports LT Y XP Lax (75553),
//   LT Y XP Strict (75554), LT Y XP V10 (75555), LT Y XP V11 (75556), LT Y XP Table Unbound (75563);
//   own state 81114 and import runner 81115 (copies of 75568/75513, so no SingleInstance codeunit is shared with another test codeunit);
//   own table 81080, xmlports 81081-81085, tests 81086
// Probe: corpus issue 657. UseLax with an unknown element and an element of another namespace in the middle of a sequence; default namespaces (xmlns="...")
// on the root, on a table element and on a field element; XmlVersionNo = V11 imports of a 1.0 declaration and of no declaration; Unbound = true on a
// table element; a namespace prefix that no node uses; InlineSchema with more field types, attributes, empty values and no rows.
// The export of a port with an unbound field element is not probed: it does not end (YXmlPortProps.al:716).
// Writer SQ (2026-10-28): xmlport 89580 with UseDefaultNamespace = true and no DefaultNamespace: export text and imports by root namespace (SqUseDefaultNamespace_NoDefaultNamespace).
// BC versions: 27-29

table 81080 "BD XP Types"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Amt; Decimal) { }
        field(4; D; Date) { }
        field(5; B; Boolean) { }
        field(6; Opt; Option) { OptionMembers = Alpha,Beta; }
        field(7; DT; DateTime) { }
        field(8; Cd; Code[10]) { }
        field(9; T; Time) { }
        field(10; Big; BigInteger) { }
        field(11; Dur; Duration) { }
        field(12; G; Guid) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

xmlport 81081 "BD XP Inline Types"
{
    Format = Xml;
    Direction = Both;
    UseRequestPage = false;
    InlineSchema = true;

    schema
    {
        textelement(Root)
        {
            tableelement(Rw; "BD XP Types")
            {
                XmlName = 'Row';
                fieldelement(Id; Rw.Id) { }
                fieldelement(Name; Rw.Name) { }
                fieldelement(Amt; Rw.Amt) { }
                fieldelement(D; Rw.D) { }
                fieldelement(B; Rw.B) { }
                fieldelement(Opt; Rw.Opt) { }
                fieldelement(DT; Rw.DT) { }
                fieldelement(Cd; Rw.Cd) { }
                fieldelement(T; Rw.T) { }
                fieldelement(Big; Rw.Big) { }
                fieldelement(Dur; Rw.Dur) { }
                fieldelement(G; Rw.G) { }
            }
        }
    }
}

xmlport 81082 "BD XP Inline Attrs"
{
    Format = Xml;
    Direction = Both;
    UseRequestPage = false;
    InlineSchema = true;

    schema
    {
        textelement(Root)
        {
            tableelement(Rw; "BD XP Types")
            {
                XmlName = 'Row';
                MinOccurs = Zero;
                fieldattribute(Id; Rw.Id) { }
                fieldattribute(Amt; Rw.Amt) { }
                fieldattribute(B; Rw.B) { Occurrence = Optional; }
                textattribute(Note) { }
                fieldelement(Name; Rw.Name) { }
                textelement(Extra) { MinOccurs = Zero; }
            }
        }
    }
}

xmlport 81083 "BD XP Unused Prefix"
{
    Format = Xml;
    Direction = Both;
    UseRequestPage = false;
    Namespaces = p = 'urn:bd-p', q = 'urn:bd-q';

    schema
    {
        textelement(Root)
        {
            tableelement(Rw; "LT Y Item")
            {
                XmlName = 'Item';
                fieldelement(Id; Rw.Id) { NamespacePrefix = 'p'; }
                fieldelement(Name; Rw.Name) { }
            }
        }
    }
}

xmlport 81084 "BD XP No Prefix Used"
{
    Format = Xml;
    Direction = Both;
    UseRequestPage = false;
    Namespaces = q = 'urn:bd-q';

    schema
    {
        textelement(Root)
        {
            tableelement(Rw; "LT Y Item")
            {
                XmlName = 'Item';
                fieldelement(Id; Rw.Id) { }
                fieldelement(Name; Rw.Name) { }
            }
        }
    }
}

xmlport 81085 "BD XP Default Ns"
{
    Format = Xml;
    Direction = Both;
    UseRequestPage = false;
    DefaultNamespace = 'urn:bd-default';
    UseDefaultNamespace = true;

    schema
    {
        textelement(Root)
        {
            tableelement(Rw; "LT Y Item")
            {
                XmlName = 'Item';
                fieldelement(Id; Rw.Id) { }
                fieldelement(Name; Rw.Name) { }
            }
        }
    }
}

codeunit 81086 "BD XmlPort Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Codeunit "BD XP State";

    local procedure ExportText(XmlPortId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(XmlPortId, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line + '|';
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryExport(XmlPortId: Integer; var Result: Text)
    begin
        Result := ExportText(XmlPortId);
    end;

    local procedure Export(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer)
    var
        Result: Text;
    begin
        ClearLastError();
        if TryExport(XmlPortId, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.Observe(Name, 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure SeedTypes(WithValues: Boolean)
    var
        R: Record "BD XP Types";
    begin
        R.DeleteAll();
        R.Init();
        R.Id := 1;
        if WithValues then begin
            R.Name := 'Alpha & <b>';
            R.Amt := -1234.5;
            R.D := DMY2Date(5, 3, 2024);
            R.B := true;
            R.Opt := R.Opt::Beta;
            R.DT := CreateDateTime(DMY2Date(5, 3, 2024), 090507T);
            R.Cd := 'CODE1';
            R.T := 143015T;
            R.Big := 9876543210L;
            R.Dur := 90061001;
            R.G := '{5A2F6C9E-1B3D-4E8F-9A0B-1C2D3E4F5A6B}';
        end;
        R.Insert();
        Commit();
    end;

    [Test]
    procedure BdInlineSchema_FieldTypes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SeedTypes(true);
        Export(Observer, 'values', 81081);
        Observer.Expect('values', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">|  <xs:complexType name="Row">|    <xs:sequence>|      <xs:element minOccurs="1" maxOccurs="1" default="0" name="Id" type="xs:int" />|      <xs:element minOccurs="1" maxOccurs="1" name="Name" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="Amt" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="D" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="B" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="Opt" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="DT" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="Cd" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="T" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" default="0" name="Big" type="xs:long" />|      <xs:element minOccurs="1" maxOccurs="1" name="Dur" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="G" type="xs:string" />|    </xs:sequence>|  </xs:complexType>|  <xs:complexType name="Root" mixed="true">|    <xs:sequence>|      <xs:element minOccurs="1" maxOccurs="unbounded" name="Row" type="Row" />|    </xs:sequence>|  </xs:complexType>|  <xs:element name="Root" type="Root" />|</xs:schema><Row><Id>1</Id><Name>Alpha &amp; &lt;b&gt;</Name><Amt>-1,234.50</Amt><D>03/05/24</D><B>Yes</B><Opt>Beta</Opt><DT>03/05/24 09:05 AM</DT><Cd>CODE1</Cd><T> 2:30:15 PM</T><Big>9876543210</Big><Dur>1 day 1 hour 1 minute 1 second 1 millisecond</Dur><G>{5A2F6C9E-1B3D-4E8F-9A0B-1C2D3E4F5A6B}</G></Row></Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure BdInlineSchema_FieldTypesEmptyValues()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SeedTypes(false);
        Export(Observer, 'empty', 81081);
        Observer.Expect('empty', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">|  <xs:complexType name="Row">|    <xs:sequence>|      <xs:element minOccurs="1" maxOccurs="1" default="0" name="Id" type="xs:int" />|      <xs:element minOccurs="1" maxOccurs="1" name="Name" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="Amt" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="D" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="B" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="Opt" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="DT" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="Cd" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="T" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" default="0" name="Big" type="xs:long" />|      <xs:element minOccurs="1" maxOccurs="1" name="Dur" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="G" type="xs:string" />|    </xs:sequence>|  </xs:complexType>|  <xs:complexType name="Root" mixed="true">|    <xs:sequence>|      <xs:element minOccurs="1" maxOccurs="unbounded" name="Row" type="Row" />|    </xs:sequence>|  </xs:complexType>|  <xs:element name="Root" type="Root" />|</xs:schema><Row><Id>1</Id><Name /><Amt>0.00</Amt><D /><B>No</B><Opt>Alpha</Opt><DT /><Cd /><T /><Big>0</Big><Dur /><G>{00000000-0000-0000-0000-000000000000}</G></Row></Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure BdInlineSchema_NoRows()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BD XP Types";
    begin
        R.DeleteAll();
        Commit();
        Export(Observer, 'types', 81081);
        Observer.Expect('types', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">|  <xs:complexType name="Row">|    <xs:sequence>|      <xs:element minOccurs="1" maxOccurs="1" default="0" name="Id" type="xs:int" />|      <xs:element minOccurs="1" maxOccurs="1" name="Name" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="Amt" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="D" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="B" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="Opt" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="DT" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="Cd" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="T" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" default="0" name="Big" type="xs:long" />|      <xs:element minOccurs="1" maxOccurs="1" name="Dur" type="xs:string" />|      <xs:element minOccurs="1" maxOccurs="1" name="G" type="xs:string" />|    </xs:sequence>|  </xs:complexType>|  <xs:complexType name="Root" mixed="true">|    <xs:sequence>|      <xs:element minOccurs="1" maxOccurs="unbounded" name="Row" type="Row" />|    </xs:sequence>|  </xs:complexType>|  <xs:element name="Root" type="Root" />|</xs:schema><Row><Id>0</Id><Name /><Amt>0.00</Amt><D /><B>No</B><Opt>Alpha</Opt><DT /><Cd /><T /><Big>0</Big><Dur /><G>{00000000-0000-0000-0000-000000000000}</G></Row></Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure BdInlineSchema_NoRowsAttributes()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BD XP Types";
    begin
        R.DeleteAll();
        Commit();
        Export(Observer, 'attrs', 81082);
        Observer.Expect('attrs', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">|  <xs:complexType name="Row">|    <xs:sequence>|      <xs:element minOccurs="1" maxOccurs="1" name="Name" type="xs:string" />|      <xs:element minOccurs="0" maxOccurs="unbounded" name="Extra" type="xs:string" />|    </xs:sequence>|    <xs:attribute name="Id" type="xs:string" use="required" />|    <xs:attribute name="Amt" type="xs:string" use="required" />|    <xs:attribute name="B" type="xs:string" use="optional" />|    <xs:attribute name="Note" type="xs:string" use="required" />|  </xs:complexType>|  <xs:complexType name="Root" mixed="true">|    <xs:sequence>|      <xs:element minOccurs="0" maxOccurs="unbounded" name="Row" type="Row" />|    </xs:sequence>|  </xs:complexType>|  <xs:element name="Root" type="Root" />|</xs:schema></Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure BdInlineSchema_Attributes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SeedTypes(true);
        Export(Observer, 'values', 81082);
        Observer.Expect('values', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">|  <xs:complexType name="Row">|    <xs:sequence>|      <xs:element minOccurs="1" maxOccurs="1" name="Name" type="xs:string" />|      <xs:element minOccurs="0" maxOccurs="unbounded" name="Extra" type="xs:string" />|    </xs:sequence>|    <xs:attribute name="Id" type="xs:string" use="required" />|    <xs:attribute name="Amt" type="xs:string" use="required" />|    <xs:attribute name="B" type="xs:string" use="optional" />|    <xs:attribute name="Note" type="xs:string" use="required" />|  </xs:complexType>|  <xs:complexType name="Root" mixed="true">|    <xs:sequence>|      <xs:element minOccurs="0" maxOccurs="unbounded" name="Row" type="Row" />|    </xs:sequence>|  </xs:complexType>|  <xs:element name="Root" type="Root" />|</xs:schema><Row Id="1" Amt="-1,234.50" B="Yes" Note=""><Name>Alpha &amp; &lt;b&gt;</Name><Extra /></Row></Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure BdInlineSchema_AttributesEmptyValues()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SeedTypes(false);
        Export(Observer, 'empty', 81082);
        Observer.Expect('empty', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema">|  <xs:complexType name="Row">|    <xs:sequence>|      <xs:element minOccurs="1" maxOccurs="1" name="Name" type="xs:string" />|      <xs:element minOccurs="0" maxOccurs="unbounded" name="Extra" type="xs:string" />|    </xs:sequence>|    <xs:attribute name="Id" type="xs:string" use="required" />|    <xs:attribute name="Amt" type="xs:string" use="required" />|    <xs:attribute name="B" type="xs:string" use="optional" />|    <xs:attribute name="Note" type="xs:string" use="required" />|  </xs:complexType>|  <xs:complexType name="Root" mixed="true">|    <xs:sequence>|      <xs:element minOccurs="0" maxOccurs="unbounded" name="Row" type="Row" />|    </xs:sequence>|  </xs:complexType>|  <xs:element name="Root" type="Root" />|</xs:schema><Row Id="1" Amt="0.00" B="No" Note=""><Name /><Extra /></Row></Root>|');
        Observer.Verify();
    end;
}

codeunit 81114 "BD XP State"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];

    procedure Put(Name: Text; Value: Text)
    begin
        if Entries.ContainsKey(Name) then
            Entries.Set(Name, Value)
        else
            Entries.Add(Name, Value);
    end;

    procedure Get(Name: Text): Text
    begin
        if Entries.ContainsKey(Name) then
            exit(Entries.Get(Name));
        exit('<none>');
    end;
}

codeunit 81115 "BD XP Import Runner"
{
    trigger OnRun()
    var
        Seen: Codeunit "BD XP State";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        if Seen.Get('import_text').Contains('encoding="UTF-16"') then
            TempBlob.CreateOutStream(OutS, TextEncoding::UTF16)
        else
            TempBlob.CreateOutStream(OutS);
        OutS.WriteText(Seen.Get('import_text'));
        if Seen.Get('import_text').Contains('encoding="UTF-16"') then
            TempBlob.CreateInStream(InS, TextEncoding::UTF16)
        else
            TempBlob.CreateInStream(InS);
        Xmlport.Import(GetId(Seen.Get('import_id')), InS);
    end;

    local procedure GetId(Text: Text): Integer
    var
        Id: Integer;
    begin
        Evaluate(Id, Text);
        exit(Id);
    end;
}


// Writer SQ (NP lane 2026-10-28): UseDefaultNamespace = true without DefaultNamespace and without Namespaces.
xmlport 89580 "LT SQ XP Use Default Ns"
{
    Format = Xml;
    Direction = Both;
    UseRequestPage = false;
    UseDefaultNamespace = true;

    schema
    {
        textelement(Root)
        {
            tableelement(Rw; "LT Y Item")
            {
                XmlName = 'Item';
                fieldelement(Id; Rw.Id) { }
                fieldelement(Name; Rw.Name) { }
            }
        }
    }
}
