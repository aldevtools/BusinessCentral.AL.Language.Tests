// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables, log codeunit and xmlports of XpNsRuleRowsPorts.al
// Probe: imports of ports with a '' Namespaces entry whose elements repeat (aldevtools/BusinessCentral.AL.Runner#12531).
// An answer is 'OK @' plus what the triggers received, or the error code and text. Measured values were taken on BC 28.5.
// Not measured: UTF16; DefaultNamespace in the cells kept here; attributes on a repeated element; MinOccurs/MaxOccurs on a table
// element; two sibling table elements; more than two levels of nesting; rows left in the table after a failed import.
// BC versions: 27-29

codeunit 69698 "LT XNRR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XNRR Log";

    local procedure RunImport(XmlPortId: Integer; Document: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Document);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Xmlport.Import(XmlPortId, InS);
    end;

    local procedure Import(Cell: Text; XmlPortId: Integer; Document: Text; Expected: Text)
    var
        Buf: Record "LT XNRR Buf";
        Sub: Record "LT XNRR Sub";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        LineFeed: Text[1];
    begin
        Buf.DeleteAll();
        Sub.DeleteAll();
        Commit();
        Log.Take();
        ClearLastError();
        if Expected.StartsWith('OK ') then begin
            RunImport(XmlPortId, Document);
            Result := 'OK ';
        end else begin
            asserterror RunImport(XmlPortId, Document);
            Result := '!' + GetLastErrorCode() + ': ' + GetLastErrorText() + ' ';
        end;
        LineFeed[1] := 10;
        Result := (Result + '@' + Log.Take()).Replace(LineFeed, ' ');
        Observer.Observe(Cell, Result);
        Observer.Expect(Cell, Expected);
        Observer.Verify();
    end;

    [Test]
    procedure Rows_Two()
    begin
        Import('two rows', 69661,
            '<Root xmlns="urn:e"><R><RId>11</RId><RA>ra11</RA></R><R><RId>12</RId><RA>ra12</RA></R><Tail>tail</Tail></Root>',
            'OK @initR=;RId=11;RA=ra11;insR=11,ra11,;initR=;RId=12;RA=ra12;insR=12,ra12,;Tail=tail;');
    end;

    [Test]
    procedure Rows_Three()
    begin
        Import('three rows', 69661,
            '<Root xmlns="urn:e"><R><RId>11</RId><RA>ra11</RA></R><R><RId>12</RId><RA>ra12</RA></R><R><RId>13</RId><RA>ra13</RA></R><Tail>tail</Tail></Root>',
            'OK @initR=;RId=11;RA=ra11;insR=11,ra11,;initR=;RId=12;RA=ra12;insR=12,ra12,;initR=;RId=13;RA=ra13;insR=13,ra13,;Tail=tail;');
    end;

    [Test]
    procedure Rows_SecondHasOtherName()
    begin
        Import('second row renamed', 69661,
            '<Root xmlns="urn:e"><R><RId>11</RId><RA>ra11</RA></R><Zz><RId>12</RId><RA>ra12</RA></Zz><Tail>tail</Tail></Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:e'' has invalid child element ''Zz'' in namespace ''urn:e''. List of possible elements expected: ''R, Tail'' in namespace ''urn:e''. @initR=;RId=11;RA=ra11;insR=11,ra11,;');
    end;

    [Test]
    procedure Rows_SecondHasChildOutsideTheNamespace()
    begin
        Import('second row, wrong child', 69661,
            '<Root xmlns="urn:e"><R><RId>11</RId><RA>ra11</RA></R><R><RId xmlns="">12</RId><RA>ra12</RA></R><Tail>tail</Tail></Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''R'' in namespace ''urn:e'' has invalid child element ''RId''. List of possible elements expected: ''RId'' in namespace ''urn:e''. @initR=;RId=11;RA=ra11;insR=11,ra11,;initR=;');
    end;

    [Test]
    procedure Rows_TextAfterTheLastRow()
    begin
        Import('text after row 2', 69661,
            '<Root xmlns="urn:e"><R><RId>11</RId><RA>ra11</RA></R><R><RId>12</RId><RA>ra12</RA></R>xtra<Tail>tail</Tail></Root>',
            '!XmlPortMetadata: The Element <Tail> is expected by Min Occurs value: Once. Element received: <>. @initR=;RId=11;RA=ra11;insR=11,ra11,;initR=;RId=12;RA=ra12;insR=12,ra12,;');
    end;

    [Test]
    procedure Rows_TextBetweenFields()
    begin
        Import('text between fields', 69661,
            '<Root xmlns="urn:e"><R><RId>11</RId>xtra<RA>ra11</RA></R><Tail>tail</Tail></Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''R'' in namespace ''urn:e'' cannot contain text. List of possible elements expected: ''RA'' in namespace ''urn:e''. @initR=;RId=11;');
    end;

    [Test]
    procedure Rows_TextAfterTheLastField()
    begin
        Import('text after the last field of row 2', 69661,
            '<Root xmlns="urn:e"><R><RId>11</RId><RA>ra11</RA></R><R><RId>12</RId><RA>ra12</RA>xtra</R><Tail>tail</Tail></Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''R'' in namespace ''urn:e'' cannot contain text. @initR=;RId=11;RA=ra11;insR=11,ra11,;initR=;RId=12;RA=ra12;');
    end;

    [Test]
    procedure Rows_TwoThenWrongFollower()
    begin
        Import('wrong element after two rows', 69661,
            '<Root xmlns="urn:e"><R><RId>11</RId><RA>ra11</RA></R><R><RId>12</RId><RA>ra12</RA></R><Zz>tail</Zz></Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:e'' has invalid child element ''Zz'' in namespace ''urn:e''. List of possible elements expected: ''R, Tail'' in namespace ''urn:e''. @initR=;RId=11;RA=ra11;insR=11,ra11,;initR=;RId=12;RA=ra12;insR=12,ra12,;');
    end;

    [Test]
    procedure Rows_None()
    begin
        Import('no row', 69661,
            '<Root xmlns="urn:e"><Tail>tail</Tail></Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:e'' has invalid child element ''Tail'' in namespace ''urn:e''. List of possible elements expected: ''R'' in namespace ''urn:e''. @');
    end;

    [Test]
    procedure Rows_FollowerInOtherNamespace()
    begin
        Import('wrong follower, two namespaces', 69662,
            '<Root xmlns="urn:e" xmlns:ns1="urn:1"><ns1:R><ns1:RId>11</ns1:RId><ns1:RA>ra11</ns1:RA></ns1:R><ns1:R><ns1:RId>12</ns1:RId><ns1:RA>ra12</ns1:RA></ns1:R><Tail xmlns="urn:1">tail</Tail></Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:e'' has invalid child element ''Tail'' in namespace ''urn:1''. List of possible elements expected: ''R'' in namespace ''urn:1'' as well as ''Tail'' in namespace ''urn:e''. @initR=;RId=11;RA=ra11;insR=11,ra11,;initR=;RId=12;RA=ra12;insR=12,ra12,;');
    end;

    [Test]
    procedure Rows_TextEndsTheRowsWithoutFollower()
    begin
        Import('text between rows, no follower', 69663,
            '<Root xmlns="urn:e"><R><RId>11</RId><RA>ra11</RA></R>xtra<R><RId>12</RId><RA>ra12</RA></R></Root>',
            'OK @initR=;RId=11;RA=ra11;insR=11,ra11,;');
    end;

    [Test]
    procedure TextElement_SecondHasOtherName()
    begin
        Import('repeated text element, second renamed', 69664,
            '<Root xmlns="urn:e"><W><WId>11</WId><WA>wa11</WA></W><Zz><WId>12</WId><WA>wa12</WA></Zz><Tail>tail</Tail></Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:e'' has invalid child element ''Zz'' in namespace ''urn:e''. List of possible elements expected: ''W, Tail'' in namespace ''urn:e''. @WId=11;WA=wa11;');
    end;

    [Test]
    procedure Nested_TwoByTwo()
    begin
        Import('nested rows', 69665,
            '<ns1:Root xmlns:ns1="urn:1"><ns1:R><ns1:RId>11</ns1:RId><S xmlns="urn:e"><SId>111</SId><SA>sa111</SA></S><S xmlns="urn:e"><SId>112</SId><SA>sa112</SA></S><ns1:RB>rb11</ns1:RB></ns1:R><ns1:R><ns1:RId>12</ns1:RId><S xmlns="urn:e"><SId>121</SId><SA>sa121</SA></S><S xmlns="urn:e"><SId>122</SId><SA>sa122</SA></S><ns1:RB>rb12</ns1:RB></ns1:R><ns1:Tail>tail</ns1:Tail></ns1:Root>',
            'OK @initR=;RId=11;initS=;SId=111;SA=sa111;insS=111,sa111,;initS=;SId=112;SA=sa112;insS=112,sa112,;RB=rb11;insR=11,,rb11;initR=;RId=12;initS=;SId=121;SA=sa121;insS=121,sa121,;initS=;SId=122;SA=sa122;insS=122,sa122,;RB=rb12;insR=12,,rb12;Tail=tail;');
    end;

    [Test]
    procedure Nested_TextAfterTheInnerRows()
    begin
        Import('text after the inner rows', 69665,
            '<ns1:Root xmlns:ns1="urn:1"><ns1:R><ns1:RId>11</ns1:RId><S xmlns="urn:e"><SId>111</SId><SA>sa111</SA></S><ns1:RB>rb11</ns1:RB></ns1:R><ns1:R><ns1:RId>12</ns1:RId><S xmlns="urn:e"><SId>121</SId><SA>sa121</SA></S><S xmlns="urn:e"><SId>122</SId><SA>sa122</SA></S>xtra<ns1:RB>rb12</ns1:RB></ns1:R><ns1:Tail>tail</ns1:Tail></ns1:Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''R'' in namespace ''urn:1'' cannot contain text. List of possible elements expected: ''S'' in namespace ''urn:e'' as well as ''RB'' in namespace ''urn:1''. @initR=;RId=11;initS=;SId=111;SA=sa111;insS=111,sa111,;RB=rb11;insR=11,,rb11;initR=;RId=12;initS=;SId=121;SA=sa121;insS=121,sa121,;initS=;SId=122;SA=sa122;insS=122,sa122,;');
    end;

    [Test]
    procedure LateEntry_SecondRowInOtherNamespace()
    begin
        Import(''''' entry last, second row wrong', 69666,
            '<Root xmlns="urn:e" xmlns:ns1="urn:1"><R><RId>11</RId><RA>ra11</RA></R><R xmlns="urn:1"><RId xmlns="urn:e">12</RId><RA xmlns="urn:e">ra12</RA></R><Tail>tail</Tail></Root>',
            '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:e'' has invalid child element ''R'' in namespace ''urn:1''. List of possible elements expected: ''R, Tail'' in namespace ''urn:e''. @initR=;RId=11;RA=ra11;insR=11,ra11,;');
    end;
}
