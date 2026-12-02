// Batch 7 probes: xmlport container text element triggers, MinOccurs / MaxOccurs on import, a refused guarded import, declared Encoding, Xmlport.Run. Observe only.
codeunit 57180 "W7 XmlPort Probes General"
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
    local procedure TryImportOccurrence(Content: Text; var XP: XmlPort "W7 XP Occurrence")
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        XmlSource(Content, TempBlob, InS);
        XP.SetSource(InS);
        XP.Import();
    end;

    local procedure ObserveOccurrence(var Observer: Codeunit "Probe Observer"; Name: Text; Content: Text)
    var
        XP: XmlPort "W7 XP Occurrence";
    begin
        Observer.Observe(Name + ' ok', Format(TryImportOccurrence(Content, XP)));
        Observer.ObserveError(Name);
        Observer.Observe(Name + ' log', XP.GetLog());
    end;

    [Test]
    procedure Occurrence_TextElements_MissingAndOptional()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveOccurrence(Observer, 'all present', '<Root><Req>r</Req><Opt>o</Opt><Once>1</Once><Many>a</Many><Many>b</Many></Root>');
        ObserveOccurrence(Observer, 'only required', '<Root><Req>r</Req><Once>1</Once></Root>');
        ObserveOccurrence(Observer, 'required missing', '<Root><Opt>o</Opt><Once>1</Once></Root>');
        ObserveOccurrence(Observer, 'once-element missing', '<Root><Req>r</Req><Opt>o</Opt></Root>');
        ObserveOccurrence(Observer, 'empty root', '<Root/>');
        Observer.Expect('all present ok', 'Yes');
        Observer.Expect('all present|text', '');
        Observer.Expect('all present|code', '');
        Observer.Expect('all present log', 'Req=r;Opt=o;Once=1;Many=a;Many=b;Post;');
        Observer.Expect('only required ok', 'Yes');
        Observer.Expect('only required|text', '');
        Observer.Expect('only required|code', '');
        Observer.Expect('only required log', 'Req=r;Once=1;Post;');
        Observer.Expect('required missing ok', 'No');
        Observer.Expect('required missing|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Opt''. List of possible elements expected: ''Req''.');
        Observer.Expect('required missing|code', 'XmlPortInvalidXml');
        Observer.Expect('required missing log', '');
        Observer.Expect('once-element missing ok', 'No');
        Observer.Expect('once-element missing|text', 'Imported XML cannot validate with the schema: The element ''Root'' has incomplete content. List of possible elements expected: ''Opt, Once''.');
        Observer.Expect('once-element missing|code', 'XmlPortInvalidXml');
        Observer.Expect('once-element missing log', 'Req=r;Opt=o;');
        Observer.Expect('empty root ok', 'No');
        Observer.Expect('empty root|text', 'Imported XML cannot validate with the schema: The element ''Root'' has incomplete content. List of possible elements expected: ''Req''.');
        Observer.Expect('empty root|code', 'XmlPortInvalidXml');
        Observer.Expect('empty root log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Occurrence_TextElements_RepeatedAndMisplaced()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveOccurrence(Observer, 'once-element twice', '<Root><Req>r</Req><Once>1</Once><Once>2</Once></Root>');
        ObserveOccurrence(Observer, 'required twice', '<Root><Req>r</Req><Req>s</Req><Once>1</Once></Root>');
        ObserveOccurrence(Observer, 'unbounded three times', '<Root><Req>r</Req><Once>1</Once><Many>a</Many><Many>b</Many><Many>c</Many></Root>');
        ObserveOccurrence(Observer, 'order swapped', '<Root><Opt>o</Opt><Req>r</Req><Once>1</Once></Root>');
        ObserveOccurrence(Observer, 'unknown element', '<Root><Req>r</Req><Once>1</Once><Extra>x</Extra></Root>');
        ObserveOccurrence(Observer, 'unknown element first', '<Root><Extra>x</Extra><Req>r</Req><Once>1</Once></Root>');
        Observer.Expect('once-element twice ok', 'No');
        Observer.Expect('once-element twice|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Once''. List of possible elements expected: ''Many''.');
        Observer.Expect('once-element twice|code', 'XmlPortInvalidXml');
        Observer.Expect('once-element twice log', 'Req=r;Once=1;');
        Observer.Expect('required twice ok', 'Yes');
        Observer.Expect('required twice|text', '');
        Observer.Expect('required twice|code', '');
        Observer.Expect('required twice log', 'Req=r;Req=s;Once=1;Post;');
        Observer.Expect('unbounded three times ok', 'Yes');
        Observer.Expect('unbounded three times|text', '');
        Observer.Expect('unbounded three times|code', '');
        Observer.Expect('unbounded three times log', 'Req=r;Once=1;Many=a;Many=b;Many=c;Post;');
        Observer.Expect('order swapped ok', 'No');
        Observer.Expect('order swapped|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Opt''. List of possible elements expected: ''Req''.');
        Observer.Expect('order swapped|code', 'XmlPortInvalidXml');
        Observer.Expect('order swapped log', '');
        Observer.Expect('unknown element ok', 'No');
        Observer.Expect('unknown element|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Extra''. List of possible elements expected: ''Many''.');
        Observer.Expect('unknown element|code', 'XmlPortInvalidXml');
        Observer.Expect('unknown element log', 'Req=r;Once=1;');
        Observer.Expect('unknown element first ok', 'No');
        Observer.Expect('unknown element first|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Extra''. List of possible elements expected: ''Req''.');
        Observer.Expect('unknown element first|code', 'XmlPortInvalidXml');
        Observer.Expect('unknown element first log', '');
        Observer.Verify();
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "W7 XP Row";
    begin
        exit(Row.Count());
    end;

    local procedure ImportRows(Id: Integer; Content: Text; var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        Row: Record "W7 XP Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Imported: Boolean;
    begin
        Row.DeleteAll();
        Commit();
        XmlSource(Content, TempBlob, InS);
        ClearLastError();
        Imported := Xmlport.Import(Id, InS);
        Observer.Observe(Name + ' imported', Format(Imported));
        Observer.ObserveError(Name);
        Commit();
        Observer.Observe(Name + ' rows', Format(RowCount()));
    end;

    [Test]
    procedure Occurrence_TableElement_ZeroOnceAndTwoRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ImportRows(Xmlport::"W7 XP Occ Rows", '<Root/>', Observer, 'optional, no row');
        ImportRows(Xmlport::"W7 XP Occ Rows", '<Root><T><Id>1</Id><Txt>a</Txt></T></Root>', Observer, 'optional, one row');
        ImportRows(Xmlport::"W7 XP Occ Rows", '<Root><T><Id>1</Id><Txt>a</Txt></T><T><Id>2</Id><Txt>b</Txt></T></Root>', Observer, 'optional, two rows');
        ImportRows(Xmlport::"W7 XP Rows", '<Root/>', Observer, 'default, no row');
        ImportRows(Xmlport::"W7 XP Rows", '<Root><T><Id>1</Id><Txt>a</Txt></T><T><Id>2</Id><Txt>b</Txt></T></Root>', Observer, 'default, two rows');
        Observer.Expect('optional, no row imported', 'Yes');
        Observer.Expect('optional, no row|text', '');
        Observer.Expect('optional, no row|code', '');
        Observer.Expect('optional, no row rows', '0');
        Observer.Expect('optional, one row imported', 'Yes');
        Observer.Expect('optional, one row|text', '');
        Observer.Expect('optional, one row|code', '');
        Observer.Expect('optional, one row rows', '1');
        Observer.Expect('optional, two rows imported', 'No');
        Observer.Expect('optional, two rows|text', 'Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''T''.');
        Observer.Expect('optional, two rows|code', 'XmlPortInvalidXml');
        Observer.Expect('optional, two rows rows', '0');
        Observer.Expect('default, no row imported', 'No');
        Observer.Expect('default, no row|text', 'Imported XML cannot validate with the schema: The element ''Root'' has incomplete content. List of possible elements expected: ''T''.');
        Observer.Expect('default, no row|code', 'XmlPortInvalidXml');
        Observer.Expect('default, no row rows', '0');
        Observer.Expect('default, two rows imported', 'Yes');
        Observer.Expect('default, two rows|text', '');
        Observer.Expect('default, two rows|code', '');
        Observer.Expect('default, two rows rows', '2');
        Observer.Verify();
    end;
}
