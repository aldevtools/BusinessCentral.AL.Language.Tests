// Batch 7 probes: xmlport container text element triggers, MinOccurs / MaxOccurs on import, a refused guarded import, declared Encoding, Xmlport.Run. Observe only.
codeunit 68622 "W7 XP Run Import"
{
    trigger OnRun()
    begin
        Xmlport.Run(Xmlport::"W7 XP Occ Rows", false, true);
    end;
}

codeunit 68520 "W7 XmlPort Probes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure XmlSource(Content: Text; var TempBlob: Codeunit "Temp Blob"; var InS: InStream)
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Content);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
    end;

    [TryFunction]
    local procedure TryImportContainer(Content: Text; var XP: XmlPort "W7 XP Container")
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        XmlSource(Content, TempBlob, InS);
        XP.SetSource(InS);
        XP.Import();
    end;

    [Test]
    procedure ContainerTextElement_Import_TriggerOrder()
    var
        Observer: Codeunit "Probe Observer";
        XP: XmlPort "W7 XP Container";
        XP2: XmlPort "W7 XP Container";
        XP3: XmlPort "W7 XP Container";
    begin
        Observer.Observe('child only ok', Format(TryImportContainer('<Root><Cont><Leaf>abc</Leaf></Cont></Root>', XP)));
        Observer.ObserveError('child only');
        Observer.Observe('child only log', XP.GetLog());
        Observer.Observe('text in the container ok', Format(TryImportContainer('<Root><Cont>direct<Leaf>abc</Leaf></Cont></Root>', XP2)));
        Observer.ObserveError('text in the container');
        Observer.Observe('text in the container log', XP2.GetLog());
        Observer.Observe('empty container ok', Format(TryImportContainer('<Root><Cont/></Root>', XP3)));
        Observer.ObserveError('empty container');
        Observer.Observe('empty container log', XP3.GetLog());
        Observer.Expect('child only ok', 'Yes');
        Observer.Expect('child only|text', '');
        Observer.Expect('child only|code', '');
        Observer.Expect('child only log', 'Pre;Leaf.AfterAssign=abc;Cont.AfterAssign=;Post;');
        Observer.Expect('text in the container ok', 'Yes');
        Observer.Expect('text in the container|text', '');
        Observer.Expect('text in the container|code', '');
        Observer.Expect('text in the container log', 'Pre;Leaf.AfterAssign=abc;Cont.AfterAssign=direct;Post;');
        Observer.Expect('empty container ok', 'No');
        Observer.Expect('empty container|text', 'Imported XML cannot validate with the schema: The element ''Cont'' has incomplete content. List of possible elements expected: ''Leaf''.');
        Observer.Expect('empty container|code', 'XmlPortInvalidXml');
        Observer.Expect('empty container log', 'Pre;');
        Observer.Verify();
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "W7 XP Row";
    begin
        exit(Row.Count());
    end;

    [Test]
    procedure GuardedStaticImport_RefusedBecauseAWriteIsPending()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W7 XP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Imported: Boolean;
    begin
        Row.DeleteAll();
        Commit();
        Row.Id := 100;
        Row.Insert();
        XmlSource('<Root><T><Id>1</Id><Txt>a</Txt></T></Root>', TempBlob, InS);
        ClearLastError();
        Imported := Xmlport.Import(Xmlport::"W7 XP Rows", InS);
        Observer.Observe('imported', Format(Imported));
        Observer.ObserveError('refused import');
        Observer.Observe('rows while the write is pending', Format(RowCount()));
        Observer.Observe('pending row still there', Format(Row.Get(100)));

        Commit();
        Clear(TempBlob);
        XmlSource('<Root><T><Id>1</Id><Txt>a</Txt></T></Root>', TempBlob, InS);
        Imported := Xmlport.Import(Xmlport::"W7 XP Rows", InS);
        Observer.Observe('imported after commit', Format(Imported));
        Observer.ObserveError('import after commit');
        Commit();
        Observer.Observe('rows after the second import', Format(RowCount()));
        Observer.Expect('imported', 'No');
        Observer.Expect('refused import|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('refused import|code', 'DB:Ok');
        Observer.Expect('rows while the write is pending', '1');
        Observer.Expect('pending row still there', 'Yes');
        Observer.Expect('imported after commit', 'Yes');
        Observer.Expect('import after commit|text', '');
        Observer.Expect('import after commit|code', '');
        Observer.Expect('rows after the second import', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GuardedStaticImport_BadDocumentWhileAWriteIsPending()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W7 XP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Imported: Boolean;
    begin
        Row.DeleteAll();
        Commit();
        Row.Id := 100;
        Row.Insert();
        XmlSource('<Root><Unknown/></Root>', TempBlob, InS);
        ClearLastError();
        Imported := Xmlport.Import(Xmlport::"W7 XP Rows", InS);
        Observer.Observe('imported', Format(Imported));
        Observer.ObserveError('refused import of a bad document');
        Observer.Expect('imported', 'No');
        Observer.Expect('refused import of a bad document|text', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('refused import of a bad document|code', 'DB:Ok');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRunExport()
    begin
        Xmlport.Run(Xmlport::"W7 XP Export", false, false);
    end;

    [TryFunction]
    local procedure TryRunExportWithRecord(var Row: Record "W7 XP Row")
    begin
        Xmlport.Run(Xmlport::"W7 XP Export", false, false, Row);
    end;
}
