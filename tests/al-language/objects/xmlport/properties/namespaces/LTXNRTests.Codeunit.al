// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-namespaceprefix-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); xmlports of XpNsRuleExportPorts.al and XpNsRuleImportPorts.al; LTXNRLog.Codeunit.al and LTXN1Buf.Table.al
// Probe: which prefix and xmlns an export writes for each node, and which documents an import reads (aldevtools/BusinessCentral.AL.Runner#12531).
// One port per test, chosen to tell the found rules apart from near variants. Names: the DefaultNamespace setting, a "" Namespaces entry (BlankEntry),
// the number of named prefixes, equal uris, then the root and node prefixes (export) or the layout (import: root, attribute, leaf, container,
// inner leaf, table element, field element; 1 = ns1, 2 = ns2, o = omitted, b = '', x = no attribute).
// Measured values were taken on BC 28.5. Line breaks of an exported text are removed. An import answer is 'OK @' plus what the triggers
// received, or the error code and text.
// Not measured: UTF16; Format other than Xml; optional (MinOccurs = 0) nodes; document elements in another order; import of own text.
// BC versions: 27-29

codeunit 69522 "LT XNR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XNR Log";

    local procedure Start()
    var
        Buf: Record "LT XN1 Buf";
    begin
        Buf.DeleteAll();
        Buf.Id := 7;
        Buf.Insert();
        Log.Take();
    end;

    [TryFunction]
    local procedure TryExport(XmlPortId: Integer; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
    begin
        Result := '';
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(XmlPortId, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line + '|';
        end;
    end;

    local procedure Export(var Observer: Codeunit "Probe Observer"; XmlPortId: Integer; Expected: Text) Written: Text
    var
        Result: Text;
    begin
        ClearLastError();
        if TryExport(XmlPortId, Result) then begin
            while Result.Contains('|  ') do
                Result := Result.Replace('|  ', '|');
            Written := Result.Replace('|', '');
            Observer.Observe('export', Result);
        end else
            Observer.ObserveError('export error');
        Observer.Expect('export', Expected);
        Log.Take();
    end;

    [TryFunction]
    local procedure TryImport(XmlPortId: Integer; Document: Text)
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

    local procedure Import(var Observer: Codeunit "Probe Observer"; Cell: Text; XmlPortId: Integer; Document: Text; Expected: Text)
    var
        Result: Text;
        LineFeed: Text[1];
    begin
        ClearLastError();
        Log.Take();
        if TryImport(XmlPortId, Document) then
            Result := 'OK '
        else
            Result := '!' + GetLastErrorCode() + ': ' + GetLastErrorText() + ' ';
        LineFeed[1] := 10;
        Result := (Result + '@' + Log.Take()).Replace(LineFeed, ' ');
        Observer.Observe(Cell, Result);
        Observer.Expect(Cell, Expected);
    end;

    [Test]
    procedure Export_NoDefaultNs_1Pfx_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69541, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:1" RAo="" RAb="" RA1="">|<To />|<Tb />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To />|<G1Tb />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</ns1:Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_NoDefaultNs_2Pfx_Uri12Same_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69542, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" RAo="" RAb="" RA1="" RA2="">|<To />|<Tb />|<ns1:T1 />|<ns2:T2 />|<Go GoAo="" GoAb="" GoA1="" GoA2="">|<GoTo />|<GoTb />|<ns1:GoT1 />|<ns2:GoT2 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" GbA2="">|<GbTo />|<GbTb />|<ns1:GbT1 />|<ns2:GbT2 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="" G1A2="">|<G1To />|<G1Tb />|<ns1:G1T1 />|<ns2:G1T2 />|</ns1:G1>|<ns2:G2 G2Ao="" G2Ab="" G2A1="" G2A2="">|<G2To />|<G2Tb />|<ns1:G2T1 />|<ns2:G2T2 />|</ns2:G2>|<Ro RoAo="7" RoAb="7" RoA1="7" RoA2="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|<ns2:RoF2>7</ns2:RoF2>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" RbA2="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|<ns2:RbF2>7</ns2:RbF2>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7" R1A2="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|<ns2:R1F2>7</ns2:R1F2>|</ns1:R1>|<ns2:R2 R2Ao="7" R2Ab="7" R2A1="7" R2A2="7">|<R2Fo>7</R2Fo>|<R2Fb>7</R2Fb>|<ns1:R2F1>7</ns1:R2F1>|<ns2:R2F2>7</ns2:R2F2>|</ns2:R2>|</ns1:Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_NoDefaultNs_BlankEntry_1Pfx_RootBlank_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69543, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RAo="" RAb="" RA1="" xmlns="urn:e">|<To />|<Tb />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To />|<G1Tb />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_NoDefaultNs_BlankEntry_1Pfx_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69544, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RAo="" RAb="" RA1="" xmlns="urn:1">|<To />|<Tb />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To />|<G1Tb />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_NoDefaultNs_BlankEntry_1Pfx_RootNs1_Table_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69545, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" FAo="7" FAb="7" FA1="7" xmlns="urn:1">|<Fo>7</Fo>|<Fb>7</Fb>|<ns1:F1>7</ns1:F1>|<To />|<Tb />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To />|<G1Tb />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_NoDefaultNs_BlankEntry_2Pfx_Uri12Same_RootNs2_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69546, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" RAo="" RAb="" RA1="" RA2="" xmlns="urn:1">|<To />|<Tb />|<ns1:T1 />|<ns2:T2 />|<Go GoAo="" GoAb="" GoA1="" GoA2="">|<GoTo />|<GoTb />|<ns1:GoT1 />|<ns2:GoT2 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" GbA2="">|<GbTo />|<GbTb />|<ns1:GbT1 />|<ns2:GbT2 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="" G1A2="">|<G1To />|<G1Tb />|<ns1:G1T1 />|<ns2:G1T2 />|</ns1:G1>|<ns2:G2 G2Ao="" G2Ab="" G2A1="" G2A2="">|<G2To />|<G2Tb />|<ns1:G2T1 />|<ns2:G2T2 />|</ns2:G2>|<Ro RoAo="7" RoAb="7" RoA1="7" RoA2="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|<ns2:RoF2>7</ns2:RoF2>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" RbA2="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|<ns2:RbF2>7</ns2:RbF2>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7" R1A2="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|<ns2:R1F2>7</ns2:R1F2>|</ns1:R1>|<ns2:R2 R2Ao="7" R2Ab="7" R2A1="7" R2A2="7">|<R2Fo>7</R2Fo>|<R2Fb>7</R2Fb>|<ns1:R2F1>7</ns1:R2F1>|<ns2:R2F2>7</ns2:R2F2>|</ns2:R2>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUnused_1Pfx_Uri1AsDefault_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69547, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:d" RAo="" RAb="" RA1="">|<To />|<Tb />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To />|<G1Tb />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</ns1:Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUnused_BlankEntry_1Pfx_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69548, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RAo="" RAb="" RA1="" xmlns="urn:1">|<To />|<Tb />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To />|<G1Tb />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_1Pfx_RootBare_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69549, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RAo="" RAb="" RA1="" xmlns="urn:d">|<To />|<Tb />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To />|<G1Tb />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_1Pfx_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69550, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RAo="" RAb="" RA1="" xmlns="urn:1">|<To xmlns="urn:d" />|<Tb xmlns="urn:d" />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="" xmlns="urn:d">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" xmlns="urn:d">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To xmlns="urn:d" />|<G1Tb xmlns="urn:d" />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7" xmlns="urn:d">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" xmlns="urn:d">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo xmlns="urn:d">7</R1Fo>|<R1Fb xmlns="urn:d">7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_1Pfx_Uri1AsDefault_RootBlank_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69551, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:d" RAo="" RAb="" RA1="" xmlns="urn:d">|<ns1:To />|<ns1:Tb />|<ns1:T1 />|<ns1:Go GoAo="" GoAb="" GoA1="">|<ns1:GoTo />|<ns1:GoTb />|<ns1:GoT1 />|</ns1:Go>|<ns1:Gb GbAo="" GbAb="" GbA1="">|<ns1:GbTo />|<ns1:GbTb />|<ns1:GbT1 />|</ns1:Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<ns1:G1To />|<ns1:G1Tb />|<ns1:G1T1 />|</ns1:G1>|<ns1:Ro RoAo="7" RoAb="7" RoA1="7">|<ns1:RoFo>7</ns1:RoFo>|<ns1:RoFb>7</ns1:RoFb>|<ns1:RoF1>7</ns1:RoF1>|</ns1:Ro>|<ns1:Rb RbAo="7" RbAb="7" RbA1="7">|<ns1:RbFo>7</ns1:RbFo>|<ns1:RbFb>7</ns1:RbFb>|<ns1:RbF1>7</ns1:RbF1>|</ns1:Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<ns1:R1Fo>7</ns1:R1Fo>|<ns1:R1Fb>7</ns1:R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_2Pfx_Uri12Same_RootBlank_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69552, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" RAo="" RAb="" RA1="" RA2="" xmlns="urn:d">|<To />|<Tb />|<ns2:T1 />|<ns2:T2 />|<Go GoAo="" GoAb="" GoA1="" GoA2="">|<GoTo />|<GoTb />|<ns2:GoT1 />|<ns2:GoT2 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" GbA2="">|<GbTo />|<GbTb />|<ns2:GbT1 />|<ns2:GbT2 />|</Gb>|<ns2:G1 G1Ao="" G1Ab="" G1A1="" G1A2="">|<G1To />|<G1Tb />|<ns2:G1T1 />|<ns2:G1T2 />|</ns2:G1>|<ns2:G2 G2Ao="" G2Ab="" G2A1="" G2A2="">|<G2To />|<G2Tb />|<ns2:G2T1 />|<ns2:G2T2 />|</ns2:G2>|<Ro RoAo="7" RoAb="7" RoA1="7" RoA2="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns2:RoF1>7</ns2:RoF1>|<ns2:RoF2>7</ns2:RoF2>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" RbA2="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns2:RbF1>7</ns2:RbF1>|<ns2:RbF2>7</ns2:RbF2>|</Rb>|<ns2:R1 R1Ao="7" R1Ab="7" R1A1="7" R1A2="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns2:R1F1>7</ns2:R1F1>|<ns2:R1F2>7</ns2:R1F2>|</ns2:R1>|<ns2:R2 R2Ao="7" R2Ab="7" R2A1="7" R2A2="7">|<R2Fo>7</R2Fo>|<R2Fb>7</R2Fb>|<ns2:R2F1>7</ns2:R2F1>|<ns2:R2F2>7</ns2:R2F2>|</ns2:R2>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_2Pfx_Uri12Same_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69553, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" RAo="" RAb="" RA1="" RA2="" xmlns="urn:1">|<To xmlns="urn:d" />|<Tb xmlns="urn:d" />|<ns2:T1 />|<ns2:T2 />|<Go GoAo="" GoAb="" GoA1="" GoA2="" xmlns="urn:d">|<GoTo />|<GoTb />|<ns2:GoT1 />|<ns2:GoT2 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" GbA2="" xmlns="urn:d">|<GbTo />|<GbTb />|<ns2:GbT1 />|<ns2:GbT2 />|</Gb>|<ns2:G1 G1Ao="" G1Ab="" G1A1="" G1A2="">|<G1To xmlns="urn:d" />|<G1Tb xmlns="urn:d" />|<ns2:G1T1 />|<ns2:G1T2 />|</ns2:G1>|<ns2:G2 G2Ao="" G2Ab="" G2A1="" G2A2="">|<G2To xmlns="urn:d" />|<G2Tb xmlns="urn:d" />|<ns2:G2T1 />|<ns2:G2T2 />|</ns2:G2>|<Ro RoAo="7" RoAb="7" RoA1="7" RoA2="7" xmlns="urn:d">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns2:RoF1>7</ns2:RoF1>|<ns2:RoF2>7</ns2:RoF2>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" RbA2="7" xmlns="urn:d">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns2:RbF1>7</ns2:RbF1>|<ns2:RbF2>7</ns2:RbF2>|</Rb>|<ns2:R1 R1Ao="7" R1Ab="7" R1A1="7" R1A2="7">|<R1Fo xmlns="urn:d">7</R1Fo>|<R1Fb xmlns="urn:d">7</R1Fb>|<ns2:R1F1>7</ns2:R1F1>|<ns2:R1F2>7</ns2:R1F2>|</ns2:R1>|<ns2:R2 R2Ao="7" R2Ab="7" R2A1="7" R2A2="7">|<R2Fo xmlns="urn:d">7</R2Fo>|<R2Fb xmlns="urn:d">7</R2Fb>|<ns2:R2F1>7</ns2:R2F1>|<ns2:R2F2>7</ns2:R2F2>|</ns2:R2>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_2Pfx_Uri2AsDefault_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69554, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:d" RAo="" RAb="" RA1="" RA2="" xmlns="urn:1">|<ns2:To />|<ns2:Tb />|<ns1:T1 />|<ns2:T2 />|<ns2:Go GoAo="" GoAb="" GoA1="" GoA2="">|<ns2:GoTo />|<ns2:GoTb />|<ns1:GoT1 />|<ns2:GoT2 />|</ns2:Go>|<ns2:Gb GbAo="" GbAb="" GbA1="" GbA2="">|<ns2:GbTo />|<ns2:GbTb />|<ns1:GbT1 />|<ns2:GbT2 />|</ns2:Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="" G1A2="">|<ns2:G1To />|<ns2:G1Tb />|<ns1:G1T1 />|<ns2:G1T2 />|</ns1:G1>|<ns2:G2 G2Ao="" G2Ab="" G2A1="" G2A2="">|<ns2:G2To />|<ns2:G2Tb />|<ns1:G2T1 />|<ns2:G2T2 />|</ns2:G2>|<ns2:Ro RoAo="7" RoAb="7" RoA1="7" RoA2="7">|<ns2:RoFo>7</ns2:RoFo>|<ns2:RoFb>7</ns2:RoFb>|<ns1:RoF1>7</ns1:RoF1>|<ns2:RoF2>7</ns2:RoF2>|</ns2:Ro>|<ns2:Rb RbAo="7" RbAb="7" RbA1="7" RbA2="7">|<ns2:RbFo>7</ns2:RbFo>|<ns2:RbFb>7</ns2:RbFb>|<ns1:RbF1>7</ns1:RbF1>|<ns2:RbF2>7</ns2:RbF2>|</ns2:Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7" R1A2="7">|<ns2:R1Fo>7</ns2:R1Fo>|<ns2:R1Fb>7</ns2:R1Fb>|<ns1:R1F1>7</ns1:R1F1>|<ns2:R1F2>7</ns2:R1F2>|</ns1:R1>|<ns2:R2 R2Ao="7" R2Ab="7" R2A1="7" R2A2="7">|<ns2:R2Fo>7</ns2:R2Fo>|<ns2:R2Fb>7</ns2:R2Fb>|<ns1:R2F1>7</ns1:R2F1>|<ns2:R2F2>7</ns2:R2F2>|</ns2:R2>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_3Pfx_Uri13Same_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69555, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:2" xmlns:ns3="urn:1" RAo="" RAb="" RA1="" RA2="" RA3="" xmlns="urn:1">|<To xmlns="urn:d" />|<Tb xmlns="urn:d" />|<ns3:T1 />|<ns2:T2 />|<ns3:T3 />|<Go GoAo="" GoAb="" GoA1="" GoA2="" GoA3="" xmlns="urn:d">|<GoTo />|<GoTb />|<ns3:GoT1 />|<ns2:GoT2 />|<ns3:GoT3 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" GbA2="" GbA3="" xmlns="urn:d">|<GbTo />|<GbTb />|<ns3:GbT1 />|<ns2:GbT2 />|<ns3:GbT3 />|</Gb>|<ns3:G1 G1Ao="" G1Ab="" G1A1="" G1A2="" G1A3="">|<G1To xmlns="urn:d" />|<G1Tb xmlns="urn:d" />|<ns3:G1T1 />|<ns2:G1T2 />|<ns3:G1T3 />|</ns3:G1>|<ns2:G2 G2Ao="" G2Ab="" G2A1="" G2A2="" G2A3="">|<G2To xmlns="urn:d" />|<G2Tb xmlns="urn:d" />|<ns3:G2T1 />|<ns2:G2T2 />|<ns3:G2T3 />|</ns2:G2>|<ns3:G3 G3Ao="" G3Ab="" G3A1="" G3A2="" G3A3="">|<G3To xmlns="urn:d" />|<G3Tb xmlns="urn:d" />|<ns3:G3T1 />|<ns2:G3T2 />|<ns3:G3T3 />|</ns3:G3>|<Ro RoAo="7" RoAb="7" RoA1="7" RoA2="7" RoA3="7" xmlns="urn:d">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns3:RoF1>7</ns3:RoF1>|<ns2:RoF2>7</ns2:RoF2>|<ns3:RoF3>7</ns3:RoF3>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" RbA2="7" RbA3="7" xmlns="urn:d">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns3:RbF1>7</ns3:RbF1>|<ns2:RbF2>7</ns2:RbF2>|<ns3:RbF3>7</ns3:RbF3>|</Rb>|<ns3:R1 R1Ao="7" R1Ab="7" R1A1="7" R1A2="7" R1A3="7">|<R1Fo xmlns="urn:d">7</R1Fo>|<R1Fb xmlns="urn:d">7</R1Fb>|<ns3:R1F1>7</ns3:R1F1>|<ns2:R1F2>7</ns2:R1F2>|<ns3:R1F3>7</ns3:R1F3>|</ns3:R1>|<ns2:R2 R2Ao="7" R2Ab="7" R2A1="7" R2A2="7" R2A3="7">|<' +
            'R2Fo xmlns="urn:d">7</R2Fo>|<R2Fb xmlns="urn:d">7</R2Fb>|<ns3:R2F1>7</ns3:R2F1>|<ns2:R2F2>7</ns2:R2F2>|<ns3:R2F3>7</ns3:R2F3>|</ns2:R2>|<ns3:R3 R3Ao="7" R3Ab="7" R3A1="7" R3A2="7" R3A3="7">|<R3Fo xmlns="urn:d">7</R3Fo>|<R3Fb xmlns="urn:d">7</R3Fb>|<ns3:R3F1>7</ns3:R3F1>|<ns2:R3F2>7</ns2:R3F2>|<ns3:R3F3>7</ns3:R3F3>|</ns3:R3>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_3Pfx_AllUrisSame_RootNs2_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69556, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" xmlns:ns3="urn:1" RAo="" RAb="" RA1="" RA2="" RA3="" xmlns="urn:1">|<To xmlns="urn:d" />|<Tb xmlns="urn:d" />|<ns3:T1 />|<ns3:T2 />|<ns3:T3 />|<Go GoAo="" GoAb="" GoA1="" GoA2="" GoA3="" xmlns="urn:d">|<GoTo />|<GoTb />|<ns3:GoT1 />|<ns3:GoT2 />|<ns3:GoT3 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" GbA2="" GbA3="" xmlns="urn:d">|<GbTo />|<GbTb />|<ns3:GbT1 />|<ns3:GbT2 />|<ns3:GbT3 />|</Gb>|<ns3:G1 G1Ao="" G1Ab="" G1A1="" G1A2="" G1A3="">|<G1To xmlns="urn:d" />|<G1Tb xmlns="urn:d" />|<ns3:G1T1 />|<ns3:G1T2 />|<ns3:G1T3 />|</ns3:G1>|<ns3:G2 G2Ao="" G2Ab="" G2A1="" G2A2="" G2A3="">|<G2To xmlns="urn:d" />|<G2Tb xmlns="urn:d" />|<ns3:G2T1 />|<ns3:G2T2 />|<ns3:G2T3 />|</ns3:G2>|<ns3:G3 G3Ao="" G3Ab="" G3A1="" G3A2="" G3A3="">|<G3To xmlns="urn:d" />|<G3Tb xmlns="urn:d" />|<ns3:G3T1 />|<ns3:G3T2 />|<ns3:G3T3 />|</ns3:G3>|<Ro RoAo="7" RoAb="7" RoA1="7" RoA2="7" RoA3="7" xmlns="urn:d">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns3:RoF1>7</ns3:RoF1>|<ns3:RoF2>7</ns3:RoF2>|<ns3:RoF3>7</ns3:RoF3>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" RbA2="7" RbA3="7" xmlns="urn:d">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns3:RbF1>7</ns3:RbF1>|<ns3:RbF2>7</ns3:RbF2>|<ns3:RbF3>7</ns3:RbF3>|</Rb>|<ns3:R1 R1Ao="7" R1Ab="7" R1A1="7" R1A2="7" R1A3="7">|<R1Fo xmlns="urn:d">7</R1Fo>|<R1Fb xmlns="urn:d">7</R1Fb>|<ns3:R1F1>7</ns3:R1F1>|<ns3:R1F2>7</ns3:R1F2>|<ns3:R1F3>7</ns3:R1F3>|</ns3:R1>|<ns3:R2 R2Ao="7" R2Ab="7" R2A1="7" R2A2="7" R2A3="7">|<' +
            'R2Fo xmlns="urn:d">7</R2Fo>|<R2Fb xmlns="urn:d">7</R2Fb>|<ns3:R2F1>7</ns3:R2F1>|<ns3:R2F2>7</ns3:R2F2>|<ns3:R2F3>7</ns3:R2F3>|</ns3:R2>|<ns3:R3 R3Ao="7" R3Ab="7" R3A1="7" R3A2="7" R3A3="7">|<R3Fo xmlns="urn:d">7</R3Fo>|<R3Fb xmlns="urn:d">7</R3Fb>|<ns3:R3F1>7</ns3:R3F1>|<ns3:R3F2>7</ns3:R3F2>|<ns3:R3F3>7</ns3:R3F3>|</ns3:R3>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_BlankEntry_1Pfx_Uri1AsBlank_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69557, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:e" RAo="" RAb="" RA1="" xmlns="urn:e">|<To xmlns="urn:d" />|<Tb xmlns="urn:d" />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="" xmlns="urn:d">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" xmlns="urn:d">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To xmlns="urn:d" />|<G1Tb xmlns="urn:d" />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7" xmlns="urn:d">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" xmlns="urn:d">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo xmlns="urn:d">7</R1Fo>|<R1Fb xmlns="urn:d">7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_BlankEntry_1Pfx_BlankAsDefault_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69558, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RAo="" RAb="" RA1="" xmlns="urn:1">|<To xmlns="urn:d" />|<Tb xmlns="urn:d" />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="" xmlns="urn:d">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" xmlns="urn:d">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To xmlns="urn:d" />|<G1Tb xmlns="urn:d" />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7" xmlns="urn:d">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" xmlns="urn:d">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo xmlns="urn:d">7</R1Fo>|<R1Fb xmlns="urn:d">7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_BlankEntry_2Pfx_RootNs2_Table_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69559, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:2" FAo="7" FAb="7" FA1="7" FA2="7" xmlns="urn:2">|<Fo xmlns="urn:d">7</Fo>|<Fb xmlns="urn:d">7</Fb>|<ns1:F1>7</ns1:F1>|<ns2:F2>7</ns2:F2>|<To xmlns="urn:d" />|<Tb xmlns="urn:d" />|<ns1:T1 />|<ns2:T2 />|<Go GoAo="" GoAb="" GoA1="" GoA2="" xmlns="urn:d">|<GoTo />|<GoTb />|<ns1:GoT1 />|<ns2:GoT2 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" GbA2="" xmlns="urn:d">|<GbTo />|<GbTb />|<ns1:GbT1 />|<ns2:GbT2 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="" G1A2="">|<G1To xmlns="urn:d" />|<G1Tb xmlns="urn:d" />|<ns1:G1T1 />|<ns2:G1T2 />|</ns1:G1>|<ns2:G2 G2Ao="" G2Ab="" G2A1="" G2A2="">|<G2To xmlns="urn:d" />|<G2Tb xmlns="urn:d" />|<ns1:G2T1 />|<ns2:G2T2 />|</ns2:G2>|<Ro RoAo="7" RoAb="7" RoA1="7" RoA2="7" xmlns="urn:d">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|<ns2:RoF2>7</ns2:RoF2>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" RbA2="7" xmlns="urn:d">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|<ns2:RbF2>7</ns2:RbF2>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7" R1A2="7">|<R1Fo xmlns="urn:d">7</R1Fo>|<R1Fb xmlns="urn:d">7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|<ns2:R1F2>7</ns2:R1F2>|</ns1:R1>|<ns2:R2 R2Ao="7" R2Ab="7" R2A1="7" R2A2="7">|<R2Fo xmlns="urn:d">7</R2Fo>|<R2Fb xmlns="urn:d">7</R2Fb>|<ns1:R2F1>7</ns1:R2F1>|<ns2:R2F2>7</ns2:R2F2>|</ns2:R2>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_GeneratedNs_1Pfx_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69560, StrSubstNo('<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RAo="" RAb="" RA1="" xmlns="urn:1">|<To xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|<Tb xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|<ns1:T1 />|<Go GoAo="" GoAb="" GoA1="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|<GoTo />|<GoTb />|<ns1:GoT1 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|<GbTo />|<GbTb />|<ns1:GbT1 />|</Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<G1To xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|<G1Tb xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|<ns1:G1T1 />|</ns1:G1>|<Ro RoAo="7" RoAb="7" RoA1="7" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns1:RoF1>7</ns1:RoF1>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns1:RbF1>7</ns1:RbF1>|</Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<R1Fo xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">7</R1Fo>|<R1Fb xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">7</R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|', Format(69560, 0, 9)));
        Observer.Verify();
    end;

    [Test]
    procedure Export_GeneratedNs_2Pfx_Uri12Same_RootBlank_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69561, StrSubstNo('<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" RAo="" RAb="" RA1="" RA2="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|<To />|<Tb />|<ns2:T1 />|<ns2:T2 />|<Go GoAo="" GoAb="" GoA1="" GoA2="">|<GoTo />|<GoTb />|<ns2:GoT1 />|<ns2:GoT2 />|</Go>|<Gb GbAo="" GbAb="" GbA1="" GbA2="">|<GbTo />|<GbTb />|<ns2:GbT1 />|<ns2:GbT2 />|</Gb>|<ns2:G1 G1Ao="" G1Ab="" G1A1="" G1A2="">|<G1To />|<G1Tb />|<ns2:G1T1 />|<ns2:G1T2 />|</ns2:G1>|<ns2:G2 G2Ao="" G2Ab="" G2A1="" G2A2="">|<G2To />|<G2Tb />|<ns2:G2T1 />|<ns2:G2T2 />|</ns2:G2>|<Ro RoAo="7" RoAb="7" RoA1="7" RoA2="7">|<RoFo>7</RoFo>|<RoFb>7</RoFb>|<ns2:RoF1>7</ns2:RoF1>|<ns2:RoF2>7</ns2:RoF2>|</Ro>|<Rb RbAo="7" RbAb="7" RbA1="7" RbA2="7">|<RbFo>7</RbFo>|<RbFb>7</RbFb>|<ns2:RbF1>7</ns2:RbF1>|<ns2:RbF2>7</ns2:RbF2>|</Rb>|<ns2:R1 R1Ao="7" R1Ab="7" R1A1="7" R1A2="7">|<R1Fo>7</R1Fo>|<R1Fb>7</R1Fb>|<ns2:R1F1>7</ns2:R1F1>|<ns2:R1F2>7</ns2:R1F2>|</ns2:R1>|<ns2:R2 R2Ao="7" R2Ab="7" R2A1="7" R2A2="7">|<R2Fo>7</R2Fo>|<R2Fb>7</R2Fb>|<ns2:R2F1>7</ns2:R2F1>|<ns2:R2F2>7</ns2:R2F2>|</ns2:R2>|</Root>|', Format(69561, 0, 9)));
        Observer.Verify();
    end;

    [Test]
    procedure Export_GeneratedNs_BlankEntry_1Pfx_Uri1AsDefault_RootNs1_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69562, StrSubstNo('<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:microsoft-dynamics-nav/xmlports/x%1" RAo="" RAb="" RA1="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|<ns1:To />|<ns1:Tb />|<ns1:T1 />|<ns1:Go GoAo="" GoAb="" GoA1="">|<ns1:GoTo />|<ns1:GoTb />|<ns1:GoT1 />|</ns1:Go>|<ns1:Gb GbAo="" GbAb="" GbA1="">|<ns1:GbTo />|<ns1:GbTb />|<ns1:GbT1 />|</ns1:Gb>|<ns1:G1 G1Ao="" G1Ab="" G1A1="">|<ns1:G1To />|<ns1:G1Tb />|<ns1:G1T1 />|</ns1:G1>|<ns1:Ro RoAo="7" RoAb="7" RoA1="7">|<ns1:RoFo>7</ns1:RoFo>|<ns1:RoFb>7</ns1:RoFb>|<ns1:RoF1>7</ns1:RoF1>|</ns1:Ro>|<ns1:Rb RbAo="7" RbAb="7" RbA1="7">|<ns1:RbFo>7</ns1:RbFo>|<ns1:RbFb>7</ns1:RbFb>|<ns1:RbF1>7</ns1:RbF1>|</ns1:Rb>|<ns1:R1 R1Ao="7" R1Ab="7" R1A1="7">|<ns1:R1Fo>7</ns1:R1Fo>|<ns1:R1Fb>7</ns1:R1Fb>|<ns1:R1F1>7</ns1:R1F1>|</ns1:R1>|</Root>|', Format(69562, 0, 9)));
        Observer.Verify();
    end;

    [Test]
    procedure Export_NoDefaultNs_BlankEntry_1Pfx_RootNs1_AllPrefixes_RootOwnText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69563, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RA="a" xmlns="urn:1">|<Ho HoA="a">|<HoT />h</Ho>|<Jo JoA="a">|<ns1:JoT />j</Jo>|<Hb HbA="a">|<HbT />h</Hb>|<Jb JbA="a">|<ns1:JbT />j</Jb>|<ns1:H1 H1A="a">|<H1T />h</ns1:H1>|<ns1:J1 J1A="a">|<ns1:J1T />j</ns1:J1>|<ns1:K>|<L>|<LT />l</L>|</ns1:K>r</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_1Pfx_RootNs1_AllPrefixes_B()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69564, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RA="a" xmlns="urn:1">|<Ho HoA="a" xmlns="urn:d">|<HoT />h</Ho>|<Jo JoA="a" xmlns="urn:d">|<ns1:JoT />j</Jo>|<Hb HbA="a" xmlns="urn:d">|<HbT />h</Hb>|<Jb JbA="a" xmlns="urn:d">|<ns1:JbT />j</Jb>|<ns1:H1 H1A="a">|<H1T xmlns="urn:d" />h</ns1:H1>|<ns1:J1 J1A="a">|<ns1:J1T />j</ns1:J1>|<ns1:K>|<L xmlns="urn:d">|<LT />l</L>|</ns1:K>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_2Pfx_Uri12Same_RootBare_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69565, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" RA="a" xmlns="urn:d">|<Ho HoA="a">|<HoT />h</Ho>|<Jo JoA="a">|<ns2:JoT />j</Jo>|<Hb HbA="a">|<HbT />h</Hb>|<Jb JbA="a">|<ns2:JbT />j</Jb>|<ns2:H1 H1A="a">|<H1T />h</ns2:H1>|<ns2:J1 J1A="a">|<ns2:J1T />j</ns2:J1>|<ns2:H2 H2A="a">|<H2T />h</ns2:H2>|<ns2:J2 J2A="a">|<ns2:J2T />j</ns2:J2>|<ns2:K>|<L>|<LT />l</L>|</ns2:K>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Export_DefaultNsUsed_3Pfx_RootNs3_Table_AllPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Export(Observer, 69566, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:2" xmlns:ns3="urn:3" xmlns="urn:3">|<Ho HoA="a" xmlns="urn:d">|<HoT />h</Ho>|<Jo JoA="a" xmlns="urn:d">|<ns3:JoT />j</Jo>|<Hb HbA="a" xmlns="urn:d">|<HbT />h</Hb>|<Jb JbA="a" xmlns="urn:d">|<ns3:JbT />j</Jb>|<ns1:H1 H1A="a">|<H1T xmlns="urn:d" />h</ns1:H1>|<ns1:J1 J1A="a">|<ns3:J1T />j</ns1:J1>|<ns2:H2 H2A="a">|<H2T xmlns="urn:d" />h</ns2:H2>|<ns2:J2 J2A="a">|<ns3:J2T />j</ns2:J2>|<ns3:H3 H3A="a">|<H3T xmlns="urn:d" />h</ns3:H3>|<ns3:J3 J3A="a">|<ns3:J3T />j</ns3:J3>|<ns3:K>|<L xmlns="urn:d">|<LT />l</L>|</ns3:K>|</Root>|');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_BlankEntry_0Pfx_RootBare_BareAndNamed()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69567, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root RA="v" xmlns="urn:e">|<Eo>v</Eo>|<G>|<GT>v</GT>|</G>|<R>|<RF>7</RF>|</R>|</Root>|');
        Import(Observer, 'own', 69567, Written, 'OK @RA=v;Eo=v;GT=v;RF=7;');
        Import(Observer, 'renamed', 69567, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), 'OK @RA=v;Eo=v;GT=v;RF=7;');
        Import(Observer, 'none', 69567, '<Root RA="a"><Eo>t</Eo><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=a;Eo=t;GT=g;RF=7;');
        Import(Observer, 'wrong', 69567, '<Root xmlns="urn:wrong" RA="a"><Eo>t</Eo><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'e', 69567, '<Root xmlns="urn:e" RA="a"><Eo>t</Eo><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=a;Eo=t;GT=g;RF=7;');
        Import(Observer, 'd', 69567, '<Root xmlns="urn:d" RA="a"><Eo>t</Eo><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_1Pfx_Text_Layout_1x11111()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69568, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:1">|<ns1:E>v</ns1:E>|<ns1:G>|<ns1:GT>v</ns1:GT>|</ns1:G>|<ns1:R>|<ns1:RF>7</ns1:RF>|</ns1:R>|</ns1:Root>|');
        Import(Observer, 'own', 69568, Written, 'OK @E=v;GT=v;RF=7;');
        Import(Observer, 'renamed', 69568, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typed', 69568, '<ns1:Root xmlns:ns1="urn:1"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', 'OK @E=t;GT=g;RF=7;');
        Import(Observer, 'typedzz', 69568, '<zz1:Root xmlns:zz1="urn:1"><zz1:E>t</zz1:E><zz1:G><zz1:GT>g</zz1:GT></zz1:G><zz1:R><zz1:RF>7</zz1:RF></zz1:R></zz1:Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69568, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:d"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'typede', 69568, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:e"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'root1', 69568, '<ns1:Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:1'' has invalid child element ''E''. List of possible elements expected: ''E'' in namespace ''urn:1''. @');
        Import(Observer, 'none', 69568, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69568, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69568, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'e', 69568, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69568, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_1Pfx_Text_Layout_1xo1111()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69569, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:1">|<E>v</E>|<ns1:G>|<ns1:GT>v</ns1:GT>|</ns1:G>|<ns1:R>|<ns1:RF>7</ns1:RF>|</ns1:R>|</ns1:Root>|');
        Import(Observer, 'own', 69569, Written, '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'renamed', 69569, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'typed', 69569, '<ns1:Root xmlns:ns1="urn:1"><E>t</E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'typedzz', 69569, '<zz1:Root xmlns:zz1="urn:1"><E>t</E><zz1:G><zz1:GT>g</zz1:GT></zz1:G><zz1:R><zz1:RF>7</zz1:RF></zz1:R></zz1:Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'typedd', 69569, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:d"><E>t</E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'typede', 69569, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:e"><E>t</E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'root1', 69569, '<ns1:Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'none', 69569, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'wrong', 69569, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, '1', 69569, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'e', 69569, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'd', 69569, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_1Pfx_Text_Layout_ox1oooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69570, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1">|<ns1:E>v</ns1:E>|<G>|<GT>v</GT>|</G>|<R>|<RF>7</RF>|</R>|</Root>|');
        Import(Observer, 'own', 69570, Written, 'OK @E=v;GT=v;RF=7;');
        Import(Observer, 'renamed', 69570, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortMetadata: The Element <E> is expected by Min Occurs value: Once. Element received: <zz1:E>. @');
        Import(Observer, 'typed', 69570, '<Root xmlns:ns1="urn:1"><ns1:E>t</ns1:E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @E=t;GT=g;RF=7;');
        Import(Observer, 'typedzz', 69570, '<Root xmlns:zz1="urn:1"><zz1:E>t</zz1:E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortMetadata: The Element <E> is expected by Min Occurs value: Once. Element received: <zz1:E>. @');
        Import(Observer, 'typedd', 69570, '<Root xmlns:ns1="urn:1" xmlns="urn:d"><ns1:E>t</ns1:E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typede', 69570, '<Root xmlns:ns1="urn:1" xmlns="urn:e"><ns1:E>t</ns1:E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'root1', 69570, '<Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''E''. List of possible elements expected: ''E'' in namespace ''urn:1''. @');
        Import(Observer, 'none', 69570, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''E''. List of possible elements expected: ''E'' in namespace ''urn:1''. @');
        Import(Observer, 'wrong', 69570, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69570, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'e', 69570, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69570, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_1Pfx_Text_Layout_oxo1ooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69571, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1">|<E>v</E>|<ns1:G>|<GT>v</GT>|</ns1:G>|<R>|<RF>7</RF>|</R>|</Root>|');
        Import(Observer, 'own', 69571, Written, '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'renamed', 69571, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'typed', 69571, '<Root xmlns:ns1="urn:1"><E>t</E><ns1:G><GT>g</GT></ns1:G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'typedzz', 69571, '<Root xmlns:zz1="urn:1"><E>t</E><zz1:G><GT>g</GT></zz1:G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'typedd', 69571, '<Root xmlns:ns1="urn:1" xmlns="urn:d"><E>t</E><ns1:G><GT>g</GT></ns1:G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'typede', 69571, '<Root xmlns:ns1="urn:1" xmlns="urn:e"><E>t</E><ns1:G><GT>g</GT></ns1:G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'root1', 69571, '<Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'none', 69571, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'wrong', 69571, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, '1', 69571, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'e', 69571, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Import(Observer, 'd', 69571, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortNodeProcess: The prefix  is not defined in the Namespaces property of the XMLPort. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_2Pfx_Uri12Same_Text_Layout_1x11111()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69572, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1">|<ns1:E>v</ns1:E>|<ns1:G>|<ns1:GT>v</ns1:GT>|</ns1:G>|<ns1:R>|<ns1:RF>7</ns1:RF>|</ns1:R>|</ns1:Root>|');
        Import(Observer, 'own', 69572, Written, 'OK @E=v;GT=v;RF=7;');
        Import(Observer, 'renamed', 69572, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typed', 69572, '<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', 'OK @E=t;GT=g;RF=7;');
        Import(Observer, 'typedzz', 69572, '<zz1:Root xmlns:zz1="urn:1" xmlns:zz2="urn:1"><zz1:E>t</zz1:E><zz1:G><zz1:GT>g</zz1:GT></zz1:G><zz1:R><zz1:RF>7</zz1:RF></zz1:R></zz1:Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69572, '<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" xmlns="urn:d"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', 'OK @E=t;GT=g;RF=7;');
        Import(Observer, 'typede', 69572, '<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" xmlns="urn:e"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', 'OK @E=t;GT=g;RF=7;');
        Import(Observer, 'root1', 69572, '<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:1'' has invalid child element ''E''. List of possible elements expected: ''E'' in namespace ''urn:1''. @');
        Import(Observer, 'none', 69572, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69572, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69572, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'e', 69572, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69572, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '2', 69572, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_BlankEntry_1Pfx_Text_Layout_1111111()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69573, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RA="v" xmlns="urn:1">|<ns1:E>v</ns1:E>|<ns1:G>|<ns1:GT>v</ns1:GT>|</ns1:G>|<ns1:R>|<ns1:RF>7</ns1:RF>|</ns1:R>|</Root>|');
        Import(Observer, 'own', 69573, Written, '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'renamed', 69573, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typed', 69573, '<ns1:Root xmlns:ns1="urn:1" RA="7"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'typedzz', 69573, '<zz1:Root xmlns:zz1="urn:1" RA="7"><zz1:E>t</zz1:E><zz1:G><zz1:GT>g</zz1:GT></zz1:G><zz1:R><zz1:RF>7</zz1:RF></zz1:R></zz1:Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69573, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:d" RA="7"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'typede', 69573, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:e" RA="7"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'root1', 69573, '<ns1:Root xmlns:ns1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:1'' has invalid child element ''E''. List of possible elements expected: ''E'' in namespace ''urn:1''. @RA=7;');
        Import(Observer, 'none', 69573, '<Root RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69573, '<Root xmlns="urn:wrong" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69573, '<Root xmlns="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'e', 69573, '<Root xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'd', 69573, '<Root xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_BlankEntry_1Pfx_Text_Layout_1x1o111()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69574, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns="urn:1">|<ns1:E>v</ns1:E>|<G>|<ns1:GT>v</ns1:GT>|</G>|<ns1:R>|<ns1:RF>7</ns1:RF>|</ns1:R>|</Root>|');
        Import(Observer, 'own', 69574, Written, '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'renamed', 69574, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'typed', 69574, '<ns1:Root xmlns:ns1="urn:1"><ns1:E>t</ns1:E><G><ns1:GT>g</ns1:GT></G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'typedzz', 69574, '<zz1:Root xmlns:zz1="urn:1"><zz1:E>t</zz1:E><G><zz1:GT>g</zz1:GT></G><zz1:R><zz1:RF>7</zz1:RF></zz1:R></zz1:Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'typedd', 69574, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:d"><ns1:E>t</ns1:E><G><ns1:GT>g</ns1:GT></G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'typede', 69574, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:e"><ns1:E>t</ns1:E><G><ns1:GT>g</ns1:GT></G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'root1', 69574, '<ns1:Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'none', 69574, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'wrong', 69574, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, '1', 69574, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'e', 69574, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Import(Observer, 'd', 69574, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:1:GT'' element is not declared. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_BlankEntry_1Pfx_Text_Layout_oxooo1o()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69575, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns="urn:e">|<E>v</E>|<G>|<GT>v</GT>|</G>|<ns1:R>|<RF>7</RF>|</ns1:R>|</Root>|');
        Import(Observer, 'own', 69575, Written, '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'renamed', 69575, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'typed', 69575, '<Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><ns1:R><RF>7</RF></ns1:R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'typedzz', 69575, '<Root xmlns:zz1="urn:1"><E>t</E><G><GT>g</GT></G><zz1:R><RF>7</RF></zz1:R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'typedd', 69575, '<Root xmlns:ns1="urn:1" xmlns="urn:d"><E>t</E><G><GT>g</GT></G><ns1:R><RF>7</RF></ns1:R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'typede', 69575, '<Root xmlns:ns1="urn:1" xmlns="urn:e"><E>t</E><G><GT>g</GT></G><ns1:R><RF>7</RF></ns1:R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'root1', 69575, '<Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'none', 69575, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'wrong', 69575, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, '1', 69575, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'e', 69575, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Import(Observer, 'd', 69575, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortImport:XmlSchema: The ''urn:e:RF'' element is not declared. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_NoDefaultNs_BlankEntry_1Pfx_Uri1AsBlank_Text_Layout_o1ooooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69576, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:e" RA="v" xmlns="urn:e">|<E>v</E>|<G>|<GT>v</GT>|</G>|<R>|<RF>7</RF>|</R>|</Root>|');
        Import(Observer, 'own', 69576, Written, 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'renamed', 69576, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'typed', 69576, '<Root xmlns:ns1="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'typedzz', 69576, '<Root xmlns:zz1="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'typedd', 69576, '<Root xmlns:ns1="urn:e" xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typede', 69576, '<Root xmlns:ns1="urn:e" xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'root1', 69576, '<Root xmlns:ns1="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'none', 69576, '<Root RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'wrong', 69576, '<Root xmlns="urn:wrong" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69576, '<Root xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'e', 69576, '<Root xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'd', 69576, '<Root xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUnused_1Pfx_Uri1AsDefault_Text_Layout_o1ooooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69577, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:d" RA="v">|<E>v</E>|<G>|<GT>v</GT>|</G>|<R>|<RF>7</RF>|</R>|</Root>|');
        Import(Observer, 'own', 69577, Written, 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'renamed', 69577, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'typed', 69577, '<Root xmlns:ns1="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'typedzz', 69577, '<Root xmlns:zz1="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'typedd', 69577, '<Root xmlns:ns1="urn:d" xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:d:Root'' element is not declared. @');
        Import(Observer, 'typede', 69577, '<Root xmlns:ns1="urn:d" xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'root1', 69577, '<Root xmlns:ns1="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'none', 69577, '<Root RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'wrong', 69577, '<Root xmlns="urn:wrong" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69577, '<Root xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:d:Root'' element is not declared. @');
        Import(Observer, 'e', 69577, '<Root xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69577, '<Root xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:d:Root'' element is not declared. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUsed_1Pfx_Text_Layout_1111111()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69578, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RA="v" xmlns="urn:1">|<ns1:E>v</ns1:E>|<ns1:G>|<ns1:GT>v</ns1:GT>|</ns1:G>|<ns1:R>|<ns1:RF>7</ns1:RF>|</ns1:R>|</Root>|');
        Import(Observer, 'own', 69578, Written, '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'renamed', 69578, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typed', 69578, '<ns1:Root xmlns:ns1="urn:1" RA="7"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'typedzz', 69578, '<zz1:Root xmlns:zz1="urn:1" RA="7"><zz1:E>t</zz1:E><zz1:G><zz1:GT>g</zz1:GT></zz1:G><zz1:R><zz1:RF>7</zz1:RF></zz1:R></zz1:Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69578, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:d" RA="7"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'typede', 69578, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:e" RA="7"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'root1', 69578, '<ns1:Root xmlns:ns1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortMetadata: The Element <E> is expected by Min Occurs value: Once. Element received: <ns1:Root>. @RA=7;');
        Import(Observer, 'none', 69578, '<Root RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69578, '<Root xmlns="urn:wrong" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69578, '<Root xmlns="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'e', 69578, '<Root xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69578, '<Root xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUsed_1Pfx_Text_Layout_o1ooooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69579, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RA="v" xmlns="urn:d">|<E>v</E>|<G>|<GT>v</GT>|</G>|<R>|<RF>7</RF>|</R>|</Root>|');
        Import(Observer, 'own', 69579, Written, 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'renamed', 69579, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'typed', 69579, '<Root xmlns:ns1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedzz', 69579, '<Root xmlns:zz1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69579, '<Root xmlns:ns1="urn:1" xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'typede', 69579, '<Root xmlns:ns1="urn:1" xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'root1', 69579, '<Root xmlns:ns1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'none', 69579, '<Root RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69579, '<Root xmlns="urn:wrong" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69579, '<Root xmlns="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'e', 69579, '<Root xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69579, '<Root xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUsed_1Pfx_Text_Layout_oxooooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69580, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns="urn:d">|<E>v</E>|<G>|<GT>v</GT>|</G>|<R>|<RF>7</RF>|</R>|</Root>|');
        Import(Observer, 'own', 69580, Written, '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'renamed', 69580, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'typed', 69580, '<Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedzz', 69580, '<Root xmlns:zz1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69580, '<Root xmlns:ns1="urn:1" xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'typede', 69580, '<Root xmlns:ns1="urn:1" xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'root1', 69580, '<Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'none', 69580, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69580, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69580, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'e', 69580, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69580, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @E=t;GT=g;RF=7;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUsed_1Pfx_Uri1AsDefault_Text_Layout_o1ooooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69581, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:d" RA="v" xmlns="urn:d">|<ns1:E>v</ns1:E>|<ns1:G>|<ns1:GT>v</ns1:GT>|</ns1:G>|<ns1:R>|<ns1:RF>7</ns1:RF>|</ns1:R>|</Root>|');
        Import(Observer, 'own', 69581, Written, '!XmlPortMetadata: The Element <E> is expected by Min Occurs value: Once. Element received: <ns1:E>. @RA=v;');
        Import(Observer, 'renamed', 69581, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortMetadata: The Element <E> is expected by Min Occurs value: Once. Element received: <zz1:E>. @RA=v;');
        Import(Observer, 'typed', 69581, '<Root xmlns:ns1="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedzz', 69581, '<Root xmlns:zz1="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69581, '<Root xmlns:ns1="urn:d" xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'typede', 69581, '<Root xmlns:ns1="urn:d" xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'root1', 69581, '<Root xmlns:ns1="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'none', 69581, '<Root RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69581, '<Root xmlns="urn:wrong" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69581, '<Root xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'e', 69581, '<Root xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69581, '<Root xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUsed_2Pfx_Uri12Same_Text_Layout_1x11111()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69582, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" xmlns="urn:1">|<ns2:E>v</ns2:E>|<ns2:G>|<ns2:GT>v</ns2:GT>|</ns2:G>|<ns2:R>|<ns2:RF>7</ns2:RF>|</ns2:R>|</Root>|');
        Import(Observer, 'own', 69582, Written, '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'renamed', 69582, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'typed', 69582, '<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'typedzz', 69582, '<zz1:Root xmlns:zz1="urn:1" xmlns:zz2="urn:1"><zz1:E>t</zz1:E><zz1:G><zz1:GT>g</zz1:GT></zz1:G><zz1:R><zz1:RF>7</zz1:RF></zz1:R></zz1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'typedd', 69582, '<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" xmlns="urn:d"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'typede', 69582, '<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1" xmlns="urn:e"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'root1', 69582, '<ns1:Root xmlns:ns1="urn:1" xmlns:ns2="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'none', 69582, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69582, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69582, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'e', 69582, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69582, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '2', 69582, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUsed_BlankEntry_1Pfx_Table_Layout_1x11111()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69583, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns="urn:1">|<ns1:RK>7</ns1:RK>|<ns1:E>v</ns1:E>|<ns1:G>|<ns1:GT>v</ns1:GT>|</ns1:G>|<ns1:R>|<ns1:RF>7</ns1:RF>|</ns1:R>|</Root>|');
        Import(Observer, 'own', 69583, Written, '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'renamed', 69583, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typed', 69583, '<ns1:Root xmlns:ns1="urn:1"><ns1:RK>7</ns1:RK><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', 'OK @RK=7;E=t;GT=g;RF=7;');
        Import(Observer, 'typedzz', 69583, '<zz1:Root xmlns:zz1="urn:1"><zz1:RK>7</zz1:RK><zz1:E>t</zz1:E><zz1:G><zz1:GT>g</zz1:GT></zz1:G><zz1:R><zz1:RF>7</zz1:RF></zz1:R></zz1:Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69583, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:d"><ns1:RK>7</ns1:RK><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'typede', 69583, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:e"><ns1:RK>7</ns1:RK><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'root1', 69583, '<ns1:Root xmlns:ns1="urn:1"><RK>7</RK><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortMetadata: The Element <RK> is expected by Min Occurs value: Once. Element received: <ns1:Root>. @');
        Import(Observer, 'none', 69583, '<Root><RK>7</RK><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69583, '<Root xmlns="urn:wrong"><RK>7</RK><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69583, '<Root xmlns="urn:1"><RK>7</RK><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'e', 69583, '<Root xmlns="urn:e"><RK>7</RK><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'd', 69583, '<Root xmlns="urn:d"><RK>7</RK><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUsed_BlankEntry_1Pfx_Text_Layout_1xooooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69584, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" xmlns="urn:1">|<E xmlns="urn:d">v</E>|<G xmlns="urn:d">|<GT>v</GT>|</G>|<R xmlns="urn:d">|<RF>7</RF>|</R>|</Root>|');
        Import(Observer, 'own', 69584, Written, '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'renamed', 69584, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typed', 69584, '<ns1:Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortMetadata: The Element <E> is expected by Min Occurs value: Once. Element received: <ns1:Root>. @');
        Import(Observer, 'typedzz', 69584, '<zz1:Root xmlns:zz1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></zz1:Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69584, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'typede', 69584, '<ns1:Root xmlns:ns1="urn:1" xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'root1', 69584, '<ns1:Root xmlns:ns1="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortMetadata: The Element <E> is expected by Min Occurs value: Once. Element received: <ns1:Root>. @');
        Import(Observer, 'none', 69584, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69584, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69584, '<Root xmlns="urn:1"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'e', 69584, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'd', 69584, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUsed_BlankEntry_1Pfx_Text_Layout_o1ooooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69585, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RA="v" xmlns="urn:d">|<E>v</E>|<G>|<GT>v</GT>|</G>|<R>|<RF>7</RF>|</R>|</Root>|');
        Import(Observer, 'own', 69585, Written, 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'renamed', 69585, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'typed', 69585, '<Root xmlns:ns1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedzz', 69585, '<Root xmlns:zz1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69585, '<Root xmlns:ns1="urn:1" xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'typede', 69585, '<Root xmlns:ns1="urn:1" xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'root1', 69585, '<Root xmlns:ns1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'none', 69585, '<Root RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69585, '<Root xmlns="urn:wrong" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69585, '<Root xmlns="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'e', 69585, '<Root xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Import(Observer, 'd', 69585, '<Root xmlns="urn:d" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', 'OK @RA=7;E=t;GT=g;RF=7;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_DefaultNsUsed_BlankEntry_1Pfx_Uri1AsBlank_Text_Layout_1x11111()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69586, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:e" xmlns="urn:e">|<ns1:E>v</ns1:E>|<ns1:G>|<ns1:GT>v</ns1:GT>|</ns1:G>|<ns1:R>|<ns1:RF>7</ns1:RF>|</ns1:R>|</Root>|');
        Import(Observer, 'own', 69586, Written, '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'renamed', 69586, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'typed', 69586, '<ns1:Root xmlns:ns1="urn:e"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'typedzz', 69586, '<zz1:Root xmlns:zz1="urn:e"><zz1:E>t</zz1:E><zz1:G><zz1:GT>g</zz1:GT></zz1:G><zz1:R><zz1:RF>7</zz1:RF></zz1:R></zz1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'typedd', 69586, '<ns1:Root xmlns:ns1="urn:e" xmlns="urn:d"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'typede', 69586, '<ns1:Root xmlns:ns1="urn:e" xmlns="urn:e"><ns1:E>t</ns1:E><ns1:G><ns1:GT>g</ns1:GT></ns1:G><ns1:R><ns1:RF>7</ns1:RF></ns1:R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'root1', 69586, '<ns1:Root xmlns:ns1="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></ns1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'none', 69586, '<Root><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69586, '<Root xmlns="urn:wrong"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69586, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'e', 69586, '<Root xmlns="urn:e"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:e:Root'' element is not declared. @');
        Import(Observer, 'd', 69586, '<Root xmlns="urn:d"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_GeneratedNs_1Pfx_Text_Layout_o1ooooo()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69587, StrSubstNo('<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:ns1="urn:1" RA="v" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1">|<E>v</E>|<G>|<GT>v</GT>|</G>|<R>|<RF>7</RF>|</R>|</Root>|', Format(69587, 0, 9)));
        Import(Observer, 'own', 69587, Written, 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'renamed', 69587, Written.Replace('ns1', 'zz1').Replace('ns2', 'zz2').Replace('ns3', 'zz3'), 'OK @RA=v;E=v;GT=v;RF=7;');
        Import(Observer, 'typed', 69587, '<Root xmlns:ns1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedzz', 69587, '<Root xmlns:zz1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'typedd', 69587, StrSubstNo('<Root xmlns:ns1="urn:1" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', Format(69587, 0, 9)), '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @RA=7;');
        Import(Observer, 'typede', 69587, '<Root xmlns:ns1="urn:1" xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'root1', 69587, '<Root xmlns:ns1="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'none', 69587, '<Root RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'wrong', 69587, '<Root xmlns="urn:wrong" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, '1', 69587, '<Root xmlns="urn:1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:1:Root'' element is not declared. @');
        Import(Observer, 'e', 69587, '<Root xmlns="urn:e" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'd', 69587, StrSubstNo('<Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" RA="7"><E>t</E><G><GT>g</GT></G><R><RF>7</RF></R></Root>', Format(69587, 0, 9)), 'OK @RA=7;E=t;GT=g;RF=7;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_Schema_PrefixReturnsToRoot()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69588, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:z_1="urn:aa" xmlns:a="urn:bb" xmlns:data="urn:cc" xmlns:v="urn:dd" Alpha2="" xmlns="urn:aa">|<a:Lima3>|<z_1:Hotel4 />|</a:Lima3>|</Root>|');
        Import(Observer, 'own', 69588, Written, '!XmlPortImport:XmlSchema: The ''urn:aa:Hotel4'' element is not declared. @');
        Import(Observer, 't1', 69588, '<z_1:Root xmlns="urn:cc" xmlns:z_1="urn:aa" xmlns:a="urn:bb" xmlns:data="urn:cc" xmlns:v="urn:dd" Alpha2="7"><a:Lima3><z_1:Hotel4>t</z_1:Hotel4></a:Lima3></z_1:Root>', '!XmlPortImport:XmlSchema: The ''urn:aa:Hotel4'' element is not declared. @');
        Import(Observer, 't2', 69588, '<z_1:Root xmlns="urn:cc" xmlns:z_1="urn:aa" xmlns:a="urn:bb" xmlns:data="urn:cc" xmlns:v="urn:dd" Alpha2="7"><a:Lima3><z_1:Hotel4>t</z_1:Hotel4></a:Lima3></z_1:Root>', '!XmlPortImport:XmlSchema: The ''urn:aa:Hotel4'' element is not declared. @');
        Import(Observer, 'empty', 69588, '<z_1:Root xmlns="urn:dflt" xmlns:z_1="urn:aa" xmlns:a="urn:bb" xmlns:data="urn:cc" xmlns:v="urn:dd" Alpha2="7"><a:Lima3><z_1:Hotel4></z_1:Hotel4></a:Lima3></z_1:Root>', '!XmlPortImport:XmlSchema: The ''urn:aa:Hotel4'' element is not declared. @');
        Import(Observer, 'pos1', 69588, '<z_1:Root xmlns:z_1="urn:aa" xmlns="urn:dflt" xmlns:a="urn:bb" xmlns:data="urn:cc" xmlns:v="urn:dd" Alpha2="7"><a:Lima3><z_1:Hotel4></z_1:Hotel4></a:Lima3></z_1:Root>', '!XmlPortImport:XmlSchema: The ''urn:aa:Hotel4'' element is not declared. @');
        Import(Observer, 'pos2', 69588, '<z_1:Root xmlns:z_1="urn:aa" xmlns:a="urn:bb" xmlns:data="urn:cc" xmlns="urn:wrong" xmlns:v="urn:dd" Alpha2="7"><a:Lima3><z_1:Hotel4></z_1:Hotel4></a:Lima3></z_1:Root>', '!XmlPortImport:XmlSchema: The ''urn:aa:Hotel4'' element is not declared. @');
        Import(Observer, 'rebind', 69588, '<z_1:Root xmlns="urn:dflt" xmlns:z_1="urn:aa" xmlns:a="urn:bb" xmlns:data="urn:cc" xmlns:v="urn:dd" Alpha2="7"><a:Lima3><z_1:Hotel4 xmlns:z_1="urn:bb"></z_1:Hotel4></a:Lima3></z_1:Root>', '!XmlPortImport:XmlSchema: The ''urn:aa:Hotel4'' element is not declared. @');
        Import(Observer, 'local', 69588, '<z_1:Root xmlns="urn:dflt" xmlns:z_1="urn:aa" xmlns:a="urn:bb" xmlns:data="urn:cc" xmlns:v="urn:dd" Alpha2="7"><a:Lima3><z_1:Hotel4></z_1:Hotel4></a:Lima3></z_1:Root>', '!XmlPortImport:XmlSchema: The ''urn:aa:Hotel4'' element is not declared. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_Schema_PrefixReturnsToRoot_EqualUris()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69589, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:a="urn:ee" xmlns:xs2="urn:ee" xmlns:data="urn:ee" xmlns:pq="urn:aa" xmlns:Hdr="urn:ee" xmlns="urn:ee">|<xs2:Mike2>|<Hdr:Golf3 Fox4="">|<xs2:Fox5 Fox6="" />|</Hdr:Golf3>|</xs2:Mike2>|</Root>|');
        Import(Observer, 'own', 69589, Written, '!XmlPortImport:XmlSchema: The ''urn:ee:Fox5'' element is not declared. @');
        Import(Observer, 't1', 69589, '<xs2:Root xmlns="urn:ee" xmlns:a="urn:ee" xmlns:xs2="urn:ee" xmlns:data="urn:ee" xmlns:pq="urn:aa" xmlns:Hdr="urn:ee"><xs2:Mike2><Hdr:Golf3 Fox4="7"><xs2:Fox5 Fox6="7">t</xs2:Fox5></Hdr:Golf3></xs2:Mike2></xs2:Root>', '!XmlPortImport:XmlSchema: The ''urn:ee:Fox5'' element is not declared. @');
        Import(Observer, 't2', 69589, '<xs2:Root xmlns="urn:ee" xmlns:a="urn:ee" xmlns:xs2="urn:ee" xmlns:data="urn:ee" xmlns:pq="urn:aa" xmlns:Hdr="urn:ee"><xs2:Mike2><Hdr:Golf3 Fox4="7"><xs2:Fox5 Fox6="7">t</xs2:Fox5></Hdr:Golf3></xs2:Mike2></xs2:Root>', '!XmlPortImport:XmlSchema: The ''urn:ee:Fox5'' element is not declared. @');
        Import(Observer, 'empty', 69589, '<xs2:Root xmlns:a="urn:ee" xmlns:xs2="urn:ee" xmlns:data="urn:ee" xmlns:pq="urn:aa" xmlns:Hdr="urn:ee"><xs2:Mike2><Hdr:Golf3 Fox4="7"><xs2:Fox5 Fox6="7"></xs2:Fox5></Hdr:Golf3></xs2:Mike2></xs2:Root>', '!XmlPortImport:XmlSchema: The ''urn:ee:Fox5'' element is not declared. @');
        Import(Observer, 'pos1', 69589, '<xs2:Root xmlns="urn:ee" xmlns:a="urn:ee" xmlns:xs2="urn:ee" xmlns:data="urn:ee" xmlns:pq="urn:aa" xmlns:Hdr="urn:ee"><xs2:Mike2><Hdr:Golf3 Fox4="7"><xs2:Fox5 Fox6="7">t</xs2:Fox5></Hdr:Golf3></xs2:Mike2></xs2:Root>', '!XmlPortImport:XmlSchema: The ''urn:ee:Fox5'' element is not declared. @');
        Import(Observer, 'pos2', 69589, '<xs2:Root xmlns:a="urn:ee" xmlns="urn:ee" xmlns:xs2="urn:ee" xmlns:data="urn:ee" xmlns:pq="urn:aa" xmlns:Hdr="urn:ee"><xs2:Mike2><Hdr:Golf3 Fox4="7"><xs2:Fox5 Fox6="7">t</xs2:Fox5></Hdr:Golf3></xs2:Mike2></xs2:Root>', '!XmlPortImport:XmlSchema: The ''urn:ee:Fox5'' element is not declared. @');
        Import(Observer, 'rebind', 69589, '<xs2:Root xmlns:a="urn:ee" xmlns:xs2="urn:ee" xmlns:data="urn:ee" xmlns:pq="urn:aa" xmlns:Hdr="urn:ee"><xs2:Mike2 xmlns:xs2="urn:ee"><Hdr:Golf3 Fox4="7"><xs2:Fox5 Fox6="7">t</xs2:Fox5></Hdr:Golf3></xs2:Mike2></xs2:Root>', '!XmlPortImport:XmlSchema: The ''urn:ee:Fox5'' element is not declared. @');
        Import(Observer, 'local', 69589, '<xs2:Root xmlns="urn:ee" xmlns:a="urn:ee" xmlns:xs2="urn:ee" xmlns:data="urn:ee" xmlns:pq="urn:aa" xmlns:Hdr="urn:ee"><xs2:Mike2><Hdr:Golf3 Fox4="7"><xs2:Fox5 Fox6="7">t</xs2:Fox5></Hdr:Golf3></xs2:Mike2></xs2:Root>', '!XmlPortImport:XmlSchema: The ''urn:ee:Fox5'' element is not declared. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_Schema_PrefixReturnsBelowRoot()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69590, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Item:Root xmlns:Item="urn:aa" xmlns:data="urn:bb" xmlns:Hdr="urn:cc">|<Hdr:Cargo2 />|<data:Delta3 Alpha4="">|<data:Cargo5>7</data:Cargo5>|<Hdr:Cargo6 />|</data:Delta3>|<Hdr:Mike7>|<data:Hotel8 Delta9="">|<Hdr:Fox10 />|</data:Hotel8>|</Hdr:Mike7>|</Item:Root>|');
        Import(Observer, 'own', 69590, Written, '!XmlPortImport:XmlSchema: The ''urn:cc:Fox10'' element is not declared. @');
        Import(Observer, 't1', 69590, '<Item:Root xmlns="urn:bb" xmlns:Item="urn:aa" xmlns:data="urn:bb" xmlns:Hdr="urn:cc"><Hdr:Cargo2>t</Hdr:Cargo2><data:Delta3 Alpha4="7"><data:Cargo5>7</data:Cargo5><Hdr:Cargo6>t</Hdr:Cargo6></data:Delta3><Hdr:Mike7><data:Hotel8 Delta9="7"><Hdr:Fox10>t</Hdr:Fox10></data:Hotel8></Hdr:Mike7></Item:Root>', '!XmlPortImport:XmlSchema: The ''urn:cc:Fox10'' element is not declared. @');
        Import(Observer, 't2', 69590, '<Item:Root xmlns="urn:wrong" xmlns:Item="urn:aa" xmlns:data="urn:bb" xmlns:Hdr="urn:cc"><Hdr:Cargo2>t</Hdr:Cargo2><data:Delta3 Alpha4="7"><data:Cargo5>7</data:Cargo5><Hdr:Cargo6>t</Hdr:Cargo6></data:Delta3><Hdr:Mike7><data:Hotel8 Delta9="7"><Hdr:Fox10>t</Hdr:Fox10></data:Hotel8></Hdr:Mike7></Item:Root>', '!XmlPortImport:XmlSchema: The ''urn:cc:Fox10'' element is not declared. @');
        Import(Observer, 'empty', 69590, '<Item:Root xmlns:Item="urn:aa" xmlns:data="urn:bb" xmlns:Hdr="urn:cc"><Hdr:Cargo2></Hdr:Cargo2><data:Delta3 Alpha4="7"><data:Cargo5>7</data:Cargo5><Hdr:Cargo6></Hdr:Cargo6></data:Delta3><Hdr:Mike7><data:Hotel8 Delta9="7"><Hdr:Fox10></Hdr:Fox10></data:Hotel8></Hdr:Mike7></Item:Root>', '!XmlPortImport:XmlSchema: The ''urn:cc:Fox10'' element is not declared. @');
        Import(Observer, 'pos1', 69590, '<Item:Root xmlns:Item="urn:aa" xmlns:data="urn:bb" xmlns="urn:wrong" xmlns:Hdr="urn:cc"><Hdr:Cargo2>t</Hdr:Cargo2><data:Delta3 Alpha4="7"><data:Cargo5>7</data:Cargo5><Hdr:Cargo6></Hdr:Cargo6></data:Delta3><Hdr:Mike7><data:Hotel8 Delta9="7"><Hdr:Fox10>t</Hdr:Fox10></data:Hotel8></Hdr:Mike7></Item:Root>', '!XmlPortImport:XmlSchema: The ''urn:cc:Fox10'' element is not declared. @');
        Import(Observer, 'pos2', 69590, '<Item:Root xmlns="urn:wrong" xmlns:Item="urn:aa" xmlns:data="urn:bb" xmlns:Hdr="urn:cc"><Hdr:Cargo2>t</Hdr:Cargo2><data:Delta3 Alpha4="7"><data:Cargo5>7</data:Cargo5><Hdr:Cargo6></Hdr:Cargo6></data:Delta3><Hdr:Mike7><data:Hotel8 Delta9="7"><Hdr:Fox10>t</Hdr:Fox10></data:Hotel8></Hdr:Mike7></Item:Root>', '!XmlPortImport:XmlSchema: The ''urn:cc:Fox10'' element is not declared. @');
        Import(Observer, 'rebindroot', 69590, '<Item:Root xmlns:Item="urn:aa" xmlns="urn:wrong" xmlns:data="urn:bb" xmlns:Hdr="urn:cc"><Hdr:Cargo2>t</Hdr:Cargo2><data:Delta3 Alpha4="7"><data:Cargo5>7</data:Cargo5><Hdr:Cargo6></Hdr:Cargo6></data:Delta3><Hdr:Mike7><data:Hotel8 Delta9="7"><Hdr:Fox10>t</Hdr:Fox10></data:Hotel8></Hdr:Mike7></Item:Root>', '!XmlPortImport:XmlSchema: The ''urn:cc:Fox10'' element is not declared. @');
        Import(Observer, 'rebind', 69590, '<Item:Root xmlns:Item="urn:aa" xmlns:data="urn:bb" xmlns:Hdr="urn:cc"><Hdr:Cargo2 xmlns:Hdr="urn:cc">t</Hdr:Cargo2><data:Delta3 Alpha4="7"><data:Cargo5>7</data:Cargo5><Hdr:Cargo6></Hdr:Cargo6></data:Delta3><Hdr:Mike7><data:Hotel8 Delta9="7"><Hdr:Fox10>t</Hdr:Fox10></data:Hotel8></Hdr:Mike7></Item:Root>', '!XmlPortImport:XmlSchema: The ''urn:cc:Fox10'' element is not declared. @');
        Import(Observer, 'local', 69590, '<Item:Root xmlns:Item="urn:aa" xmlns:data="urn:bb" xmlns:Hdr="urn:cc"><Hdr:Cargo2>t</Hdr:Cargo2><data:Delta3 Alpha4="7"><data:Cargo5>7</data:Cargo5><Hdr:Cargo6></Hdr:Cargo6></data:Delta3><Hdr:Mike7><data:Hotel8 Delta9="7"><Hdr:Fox10>t</Hdr:Fox10></data:Hotel8></Hdr:Mike7></Item:Root>', '!XmlPortImport:XmlSchema: The ''urn:cc:Fox10'' element is not declared. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_Schema_BlankChildOfNamedRoot()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69591, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:data="urn:dflt" xmlns:xs2="urn:cc" xmlns:z_1="urn:dflt" xmlns="urn:dflt">|<xs2:Mike2>|<z_1:Kilo3 />|</xs2:Mike2>|<z_1:Cargo4 />|</Root>|');
        Import(Observer, 'own', 69591, Written, '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'best', 69591, '<z_1:Root xmlns="urn:dflt" xmlns:data="urn:dflt" xmlns:xs2="urn:cc" xmlns:z_1="urn:dflt"><xs2:Mike2><data:Kilo3>t</data:Kilo3></xs2:Mike2><Cargo4>t</Cargo4></z_1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:dflt'' has invalid child element ''Cargo4'' in namespace ''urn:dflt''. List of possible elements expected: ''Mike2'' in namespace ''urn:cc'' as well as ''Cargo4'' in namespace ''urn:ee''. @Kilo3=t;Mike2=;');
        Import(Observer, 'base', 69591, '<z_1:Root xmlns="urn:dflt" xmlns:data="urn:dflt" xmlns:xs2="urn:cc" xmlns:z_1="urn:dflt"><xs2:Mike2><data:Kilo3>t</data:Kilo3></xs2:Mike2><Cargo4>t</Cargo4></z_1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:dflt'' has invalid child element ''Cargo4'' in namespace ''urn:dflt''. List of possible elements expected: ''Mike2'' in namespace ''urn:cc'' as well as ''Cargo4'' in namespace ''urn:ee''. @Kilo3=t;Mike2=;');
        Import(Observer, 'late', 69591, '<z_1:Root xmlns:data="urn:dflt" xmlns="urn:dflt" xmlns:xs2="urn:cc" xmlns:z_1="urn:dflt"><xs2:Mike2><data:Kilo3>t</data:Kilo3></xs2:Mike2><Cargo4>t</Cargo4></z_1:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'r0', 69591, '<z_1:Root xmlns="urn:dflt" xmlns:data="urn:dflt" xmlns:xs2="urn:cc" xmlns:z_1="urn:dflt"><xs2:Mike2><data:Kilo3>t</data:Kilo3></xs2:Mike2><Cargo4>t</Cargo4></z_1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:dflt'' has invalid child element ''Cargo4'' in namespace ''urn:dflt''. List of possible elements expected: ''Mike2'' in namespace ''urn:cc'' as well as ''Cargo4'' in namespace ''urn:ee''. @Kilo3=t;Mike2=;');
        Import(Observer, 'r1', 69591, '<z_1:Root xmlns:data="urn:dflt" xmlns:xs2="urn:cc" xmlns:z_1="urn:dflt"><xs2:Mike2><data:Kilo3>t</data:Kilo3></xs2:Mike2><Cargo4>t</Cargo4></z_1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:dflt'' has invalid child element ''Cargo4''. List of possible elements expected: ''Mike2'' in namespace ''urn:cc'' as well as ''Cargo4'' in namespace ''urn:ee''. @Kilo3=t;Mike2=;');
        Import(Observer, 'r2', 69591, '<z_1:Root xmlns:data="urn:dflt" xmlns:xs2="urn:cc" xmlns:z_1="urn:dflt"><xs2:Mike2><data:Kilo3>t</data:Kilo3></xs2:Mike2><Cargo4>t</Cargo4></z_1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:dflt'' has invalid child element ''Cargo4''. List of possible elements expected: ''Mike2'' in namespace ''urn:cc'' as well as ''Cargo4'' in namespace ''urn:ee''. @Kilo3=t;Mike2=;');
        Import(Observer, 'other', 69591, '<z_1:Root xmlns="urn:dflt" xmlns:data="urn:dflt" xmlns:xs2="urn:cc" xmlns:z_1="urn:dflt" xmlns:yy="urn:dflt"><yy:Mike2><data:Kilo3>t</data:Kilo3></yy:Mike2><Cargo4>t</Cargo4></z_1:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Root'' in namespace ''urn:dflt'' has invalid child element ''Mike2'' in namespace ''urn:dflt''. List of possible elements expected: ''Mike2'' in namespace ''urn:cc''. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_Schema_BlankChildInDeclaredUri()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69592, StrSubstNo('<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:Hdr="urn:aa" xmlns:xs2="urn:bb" xmlns:pq="urn:cc" Delta2="" xmlns="urn:cc">|<pq:Alpha3 Echo4="7">|<Delta5 xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|<pq:India6 />|</pq:Alpha3>|</Root>|', Format(69592, 0, 9)));
        Import(Observer, 'own', 69592, Written, '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 't1', 69592, StrSubstNo('<pq:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:aa" xmlns:xs2="urn:bb" xmlns:pq="urn:cc" Delta2="7"><pq:Alpha3 Echo4="7"><Delta5>t</Delta5><pq:India6>t</pq:India6></pq:Alpha3></pq:Root>', Format(69592, 0, 9)), 'OK @Delta2=7;Echo4=7;Delta5=t;Root=;');
        Import(Observer, 't2', 69592, '<pq:Root xmlns="urn:cc" xmlns:Hdr="urn:aa" xmlns:xs2="urn:bb" xmlns:pq="urn:cc" Delta2="7"><pq:Alpha3 Echo4="7"><Delta5>t</Delta5><pq:India6>t</pq:India6></pq:Alpha3></pq:Root>', 'OK @Delta2=7;Echo4=7;Delta5=t;Root=;');
        Import(Observer, 'empty', 69592, '<pq:Root xmlns="urn:ee" xmlns:Hdr="urn:aa" xmlns:xs2="urn:bb" xmlns:pq="urn:cc" Delta2="7"><pq:Alpha3 Echo4="7"><Delta5></Delta5><pq:India6></pq:India6></pq:Alpha3></pq:Root>', 'OK @Delta2=7;Echo4=7;Delta5=;Root=;');
        Import(Observer, 'pos1', 69592, StrSubstNo('<pq:Root xmlns:Hdr="urn:aa" xmlns:xs2="urn:bb" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:pq="urn:cc" Delta2="7"><pq:Alpha3 Echo4="7"><Delta5>t</Delta5><pq:India6></pq:India6></pq:Alpha3></pq:Root>', Format(69592, 0, 9)), 'OK @Delta2=7;Echo4=7;Delta5=t;Root=;');
        Import(Observer, 'pos2', 69592, StrSubstNo('<pq:Root xmlns:Hdr="urn:aa" xmlns:xs2="urn:bb" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:pq="urn:cc" Delta2="7"><pq:Alpha3 Echo4="7"><Delta5>t</Delta5><pq:India6></pq:India6></pq:Alpha3></pq:Root>', Format(69592, 0, 9)), 'OK @Delta2=7;Echo4=7;Delta5=t;Root=;');
        Import(Observer, 'rebind', 69592, '<pq:Root xmlns="urn:bb" xmlns:Hdr="urn:aa" xmlns:xs2="urn:bb" xmlns:pq="urn:cc" Delta2="7"><pq:Alpha3 Echo4="7"><Delta5>t</Delta5><pq:India6 xmlns:pq="urn:aa"></pq:India6></pq:Alpha3></pq:Root>', 'OK @Delta2=7;Echo4=7;Delta5=t;Root=;');
        Import(Observer, 'local', 69592, '<pq:Root xmlns="urn:ee" xmlns:Hdr="urn:aa" xmlns:xs2="urn:bb" xmlns:pq="urn:cc" Delta2="7"><pq:Alpha3 Echo4="7"><Delta5 xmlns="urn:ee">t</Delta5><pq:India6></pq:India6></pq:Alpha3></pq:Root>', 'OK @Delta2=7;Echo4=7;Delta5=t;Root=;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_Schema_ChildrenCheckedBelowUnknownRoot()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69593, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:z_1="urn:aa" xmlns:data="urn:bb" xmlns="urn:bb">|<data:Cargo2 Bravo3="">|<Lima4 xmlns="urn:dflt">|<z_1:Mike5 />|<Cargo6 />|</Lima4>|</data:Cargo2>|<z_1:Echo7 Echo8="" />|<data:Golf9 Delta10="7">|<data:Fox11>7</data:Fox11>|</data:Golf9>|</Root>|');
        Import(Observer, 'own', 69593, Written, '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 't1', 69593, '<data:Root xmlns="urn:dflt" xmlns:z_1="urn:aa" xmlns:data="urn:bb"><data:Cargo2 Bravo3="7"><Lima4><z_1:Mike5>t</z_1:Mike5><Cargo6>t</Cargo6></Lima4></data:Cargo2><z_1:Echo7 Echo8="7">t</z_1:Echo7><data:Golf9 Delta10="7"><data:Fox11>7</data:Fox11></data:Golf9></data:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element cannot contain text. Content model is empty. @Bravo3=7;Mike5=t;Cargo6=t;Lima4=;Cargo2=;Echo8=7;');
        Import(Observer, 't2', 69593, '<data:Root xmlns="urn:wrong" xmlns:z_1="urn:aa" xmlns:data="urn:bb"><data:Cargo2 Bravo3="7"><Lima4><z_1:Mike5>t</z_1:Mike5><Cargo6>t</Cargo6></Lima4></data:Cargo2><z_1:Echo7 Echo8="7">t</z_1:Echo7><data:Golf9 Delta10="7"><data:Fox11>7</data:Fox11></data:Golf9></data:Root>', '!XmlPortMetadata: The Element <Lima4> is expected by Min Occurs value: Once. Element received: <data:Cargo2>. @Bravo3=7;');
        Import(Observer, 'empty', 69593, '<data:Root xmlns="urn:bb" xmlns:z_1="urn:aa" xmlns:data="urn:bb"><data:Cargo2 Bravo3="7"><Lima4><z_1:Mike5></z_1:Mike5><Cargo6></Cargo6></Lima4></data:Cargo2><z_1:Echo7 Echo8="7"></z_1:Echo7><data:Golf9 Delta10="7"><data:Fox11>7</data:Fox11></data:Golf9></data:Root>', 'OK @Bravo3=7;Mike5=;Cargo6=;Lima4=;Cargo2=;Echo8=7;Delta10=7;Fox11=7;Root=;');
        Import(Observer, 'pos1', 69593, '<data:Root xmlns="urn:dflt" xmlns:z_1="urn:aa" xmlns:data="urn:bb"><data:Cargo2 Bravo3="7"><Lima4><z_1:Mike5>t</z_1:Mike5><Cargo6>t</Cargo6></Lima4></data:Cargo2><z_1:Echo7 Echo8="7"></z_1:Echo7><data:Golf9 Delta10="7"><data:Fox11>7</data:Fox11></data:Golf9></data:Root>', 'OK @Bravo3=7;Mike5=t;Cargo6=t;Lima4=;Cargo2=;Echo8=7;Delta10=7;Fox11=7;Root=;');
        Import(Observer, 'pos2', 69593, '<data:Root xmlns:z_1="urn:aa" xmlns:data="urn:bb" xmlns="urn:dflt"><data:Cargo2 Bravo3="7"><Lima4><z_1:Mike5>t</z_1:Mike5><Cargo6>t</Cargo6></Lima4></data:Cargo2><z_1:Echo7 Echo8="7"></z_1:Echo7><data:Golf9 Delta10="7"><data:Fox11>7</data:Fox11></data:Golf9></data:Root>', 'OK @Bravo3=7;Mike5=t;Cargo6=t;Lima4=;Cargo2=;Echo8=7;Delta10=7;Fox11=7;Root=;');
        Import(Observer, 'rebind', 69593, '<data:Root xmlns="urn:dflt" xmlns:z_1="urn:aa" xmlns:data="urn:bb"><data:Cargo2 Bravo3="7"><Lima4><z_1:Mike5>t</z_1:Mike5><Cargo6>t</Cargo6></Lima4></data:Cargo2><z_1:Echo7 Echo8="7"></z_1:Echo7><data:Golf9 xmlns:data="urn:bb" Delta10="7"><data:Fox11>7</data:Fox11></data:Golf9></data:Root>', 'OK @Bravo3=7;Mike5=t;Cargo6=t;Lima4=;Cargo2=;Echo8=7;Delta10=7;Fox11=7;Root=;');
        Import(Observer, 'local', 69593, '<data:Root xmlns="urn:dflt" xmlns:z_1="urn:aa" xmlns:data="urn:bb"><data:Cargo2 Bravo3="7"><Lima4><z_1:Mike5>t</z_1:Mike5><Cargo6 xmlns="urn:bb">t</Cargo6></Lima4></data:Cargo2><z_1:Echo7 Echo8="7"></z_1:Echo7><data:Golf9 Delta10="7"><data:Fox11>7</data:Fox11></data:Golf9></data:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The element ''Lima4'' in namespace ''urn:dflt'' has invalid child element ''Cargo6'' in namespace ''urn:bb''. List of possible elements expected: ''Mike5'' in namespace ''urn:aa'' as well as ''Cargo6'' in namespace ''urn:dflt''. @Bravo3=7;Mike5=t;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_Schema_XmlnsPosition()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69594, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:data="urn:aa" xmlns:v="urn:bb" xmlns:Item="urn:cc" xmlns="urn:cc">|<data:Fox2>7</data:Fox2>|</Root>|');
        Import(Observer, 'own', 69594, Written, '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 't1', 69594, '<Item:Root xmlns="urn:dflt" xmlns:data="urn:aa" xmlns:v="urn:bb" xmlns:Item="urn:cc"><data:Fox2>7</data:Fox2></Item:Root>', 'OK @Fox2=7;');
        Import(Observer, 't2', 69594, '<Item:Root xmlns="urn:aa" xmlns:data="urn:aa" xmlns:v="urn:bb" xmlns:Item="urn:cc"><data:Fox2>7</data:Fox2></Item:Root>', 'OK @Fox2=7;');
        Import(Observer, 'empty', 69594, '<Item:Root xmlns="urn:dflt" xmlns:data="urn:aa" xmlns:v="urn:bb" xmlns:Item="urn:cc"><data:Fox2>7</data:Fox2></Item:Root>', 'OK @Fox2=7;');
        Import(Observer, 'pos1', 69594, '<Item:Root xmlns="urn:cc" xmlns:data="urn:aa" xmlns:v="urn:bb" xmlns:Item="urn:cc"><data:Fox2>7</data:Fox2></Item:Root>', 'OK @Fox2=7;');
        Import(Observer, 'pos2', 69594, '<Item:Root xmlns:data="urn:aa" xmlns:v="urn:bb" xmlns:Item="urn:cc" xmlns="urn:dflt"><data:Fox2>7</data:Fox2></Item:Root>', '!XmlPortUnexpectedAttribute: The Attribute <xmlns> is unexpected. @');
        Import(Observer, 'rebindroot', 69594, '<Item:Root xmlns:Item="urn:wrong" xmlns="urn:dflt" xmlns:data="urn:aa" xmlns:v="urn:bb"><data:Fox2>7</data:Fox2></Item:Root>', '!XmlPortElementNotFound: The element <Root> cannot be found in the object description. @');
        Import(Observer, 'rebind', 69594, '<Item:Root xmlns="urn:dflt" xmlns:data="urn:aa" xmlns:v="urn:bb" xmlns:Item="urn:cc"><data:Fox2 xmlns:data="urn:wrong">7</data:Fox2></Item:Root>', '!XmlPortMetadata: The Element <Fox2> is expected by Min Occurs value: Once. Element received: <Item:Root>. @');
        Import(Observer, 'local', 69594, '<Item:Root xmlns="urn:dflt" xmlns:data="urn:aa" xmlns:v="urn:bb" xmlns:Item="urn:cc"><data:Fox2>7</data:Fox2></Item:Root>', 'OK @Fox2=7;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_Schema_EqualUris_RootRebound()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69595, '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:Hdr="urn:bb" xmlns:data="urn:bb" xmlns:pq="urn:bb" xmlns="urn:bb">|<pq:Delta2>7</pq:Delta2>|<pq:Lima3>7</pq:Lima3>|</Root>|');
        Import(Observer, 'own', 69595, Written, '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:bb:Root'' element is not declared. @');
        Import(Observer, 't1', 69595, StrSubstNo('<Hdr:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:bb" xmlns:data="urn:bb" xmlns:pq="urn:bb"><data:Delta2>7</data:Delta2><Hdr:Lima3>7</Hdr:Lima3></Hdr:Root>', Format(69595, 0, 9)), '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:bb:Root'' element is not declared. @');
        Import(Observer, 't2', 69595, '<Hdr:Root xmlns="urn:bb" xmlns:Hdr="urn:bb" xmlns:data="urn:bb" xmlns:pq="urn:bb"><data:Delta2>7</data:Delta2><Hdr:Lima3>7</Hdr:Lima3></Hdr:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:bb:Root'' element is not declared. @');
        Import(Observer, 'empty', 69595, '<Hdr:Root xmlns="urn:bb" xmlns:Hdr="urn:bb" xmlns:data="urn:bb" xmlns:pq="urn:bb"><data:Delta2>7</data:Delta2><Hdr:Lima3>7</Hdr:Lima3></Hdr:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:bb:Root'' element is not declared. @');
        Import(Observer, 'pos1', 69595, StrSubstNo('<Hdr:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:bb" xmlns:data="urn:bb" xmlns:pq="urn:bb"><data:Delta2>7</data:Delta2><Hdr:Lima3>7</Hdr:Lima3></Hdr:Root>', Format(69595, 0, 9)), '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:bb:Root'' element is not declared. @');
        Import(Observer, 'pos2', 69595, '<Hdr:Root xmlns="urn:bb" xmlns:Hdr="urn:bb" xmlns:data="urn:bb" xmlns:pq="urn:bb"><data:Delta2>7</data:Delta2><Hdr:Lima3>7</Hdr:Lima3></Hdr:Root>', '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:bb:Root'' element is not declared. @');
        Import(Observer, 'rebindroot', 69595, StrSubstNo('<Hdr:Root xmlns:Hdr="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:data="urn:bb" xmlns:pq="urn:bb"><data:Delta2>7</data:Delta2><Hdr:Lima3>7</Hdr:Lima3></Hdr:Root>', Format(69595, 0, 9)), 'OK @Delta2=7;Lima3=7;');
        Import(Observer, 'rebind', 69595, StrSubstNo('<Hdr:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:bb" xmlns:data="urn:bb" xmlns:pq="urn:bb"><data:Delta2 xmlns:data="urn:microsoft-dynamics-nav/xmlports/x%1">7</data:Delta2><Hdr:Lima3>7</Hdr:Lima3></Hdr:Root>', Format(69595, 0, 9)), '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:bb:Root'' element is not declared. @');
        Import(Observer, 'local', 69595, StrSubstNo('<Hdr:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:bb" xmlns:data="urn:bb" xmlns:pq="urn:bb"><data:Delta2>7</data:Delta2><Hdr:Lima3>7</Hdr:Lima3></Hdr:Root>', Format(69595, 0, 9)), '!XmlPortInvalidXml: Imported XML cannot validate with the schema: The ''urn:bb:Root'' element is not declared. @');
        Observer.Verify();
    end;

    [Test]
    procedure Import_Schema_SameGlobalNameTwice()
    var
        Observer: Codeunit "Probe Observer";
        Written: Text;
    begin
        Start();
        Written := Export(Observer, 69596, StrSubstNo('<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root xmlns:Hdr="urn:aa" xmlns:a="urn:bb" Cargo2="" xmlns="urn:bb">|<Root Mike4="" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" />|<a:Bravo5 Cargo6="" />|</Root>|', Format(69596, 0, 9)));
        Import(Observer, 'own', 69596, Written, StrSubstNo('!XmlPortImport:XmlSchema: The global element ''urn:microsoft-dynamics-nav/xmlports/x%1:Root'' has already been declared. @', Format(69596, 0, 9)));
        Import(Observer, 't1', 69596, StrSubstNo('<a:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:aa" xmlns:a="urn:bb" Cargo2="7"><Root Mike4="7">t</Root><a:Bravo5 Cargo6="7">t</a:Bravo5></a:Root>', Format(69596, 0, 9)), StrSubstNo('!XmlPortImport:XmlSchema: The global element ''urn:microsoft-dynamics-nav/xmlports/x%1:Root'' has already been declared. @', Format(69596, 0, 9)));
        Import(Observer, 't2', 69596, '<a:Root xmlns="urn:bb" xmlns:Hdr="urn:aa" xmlns:a="urn:bb" Cargo2="7"><Root Mike4="7">t</Root><a:Bravo5 Cargo6="7">t</a:Bravo5></a:Root>', StrSubstNo('!XmlPortImport:XmlSchema: The global element ''urn:microsoft-dynamics-nav/xmlports/x%1:Root'' has already been declared. @', Format(69596, 0, 9)));
        Import(Observer, 'empty', 69596, StrSubstNo('<a:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:aa" xmlns:a="urn:bb" Cargo2="7"><Root Mike4="7"></Root><a:Bravo5 Cargo6="7"></a:Bravo5></a:Root>', Format(69596, 0, 9)), StrSubstNo('!XmlPortImport:XmlSchema: The global element ''urn:microsoft-dynamics-nav/xmlports/x%1:Root'' has already been declared. @', Format(69596, 0, 9)));
        Import(Observer, 'pos1', 69596, StrSubstNo('<a:Root xmlns:Hdr="urn:aa" xmlns:a="urn:bb" xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" Cargo2="7"><Root Mike4="7">t</Root><a:Bravo5 Cargo6="7">t</a:Bravo5></a:Root>', Format(69596, 0, 9)), StrSubstNo('!XmlPortImport:XmlSchema: The global element ''urn:microsoft-dynamics-nav/xmlports/x%1:Root'' has already been declared. @', Format(69596, 0, 9)));
        Import(Observer, 'pos2', 69596, StrSubstNo('<a:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:aa" xmlns:a="urn:bb" Cargo2="7"><Root Mike4="7">t</Root><a:Bravo5 Cargo6="7">t</a:Bravo5></a:Root>', Format(69596, 0, 9)), StrSubstNo('!XmlPortImport:XmlSchema: The global element ''urn:microsoft-dynamics-nav/xmlports/x%1:Root'' has already been declared. @', Format(69596, 0, 9)));
        Import(Observer, 'rebind', 69596, StrSubstNo('<a:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:aa" xmlns:a="urn:bb" Cargo2="7"><Root Mike4="7">t</Root><a:Bravo5 xmlns:a="urn:microsoft-dynamics-nav/xmlports/x%1" Cargo6="7">t</a:Bravo5></a:Root>', Format(69596, 0, 9)), StrSubstNo('!XmlPortImport:XmlSchema: The global element ''urn:microsoft-dynamics-nav/xmlports/x%1:Root'' has already been declared. @', Format(69596, 0, 9)));
        Import(Observer, 'local', 69596, StrSubstNo('<a:Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" xmlns:Hdr="urn:aa" xmlns:a="urn:bb" Cargo2="7"><Root xmlns="urn:microsoft-dynamics-nav/xmlports/x%1" Mike4="7">t</Root><a:Bravo5 Cargo6="7">t</a:Bravo5></a:Root>', Format(69596, 0, 9)), StrSubstNo('!XmlPortImport:XmlSchema: The global element ''urn:microsoft-dynamics-nav/xmlports/x%1:Root'' has already been declared. @', Format(69596, 0, 9)));
        Observer.Verify();
    end;
}
