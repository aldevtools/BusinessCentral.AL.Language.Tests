// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-createoutstream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT P89 Rec (74625), LT P89 Helper (74627), ALT Universal Query (60022), LT Y24 Row Xml (91943),
//   LT RPStr Rpt (76400); System Application codeunit "Temp Blob"
// Probe (aldevtools/BusinessCentral.AL.Runner#11954): several OutStreams on one Blob. Where does each of them write, and what stays of the other one's bytes?
//   Area: order of the writes, two and three streams, an assigned and a passed stream variable, content that exists already, each pair of encodings,
//   each writer, each step on the record between two writes and two steps (also with one stream), a whole copy through each of them, a reader between them; on a Blob field of a row, of a temporary record and on "Temp Blob".
//   Each cell is a script; its observed name is the script itself (see Play).
// Not measured here: Get of a temporary record between two writes without a Modify (its Blob then answers a Length without content),
//   Query.SaveAsCsv and Base64 as writers, two OutStreams of one File (on-premises only), a record that left its row
//   (aldevtools/BusinessCentral.AL.Runner#11730).
// Measured locally on 28.5.54976.60678; 27.5 and 29.0 by CI.
// BC versions: 27, 28, 29

codeunit 89937 "STM OutStreams One Blob"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Checks: Codeunit "Probe Observer";
        Bytes: Codeunit "LT P89 Helper";

    [Test]
    procedure TwoOutStreams_Row_SecondCreatedAfterAWrite()
    // CLAIM: an OutStream created on a Blob field of a table row after another one wrote: where each of them writes next.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd B+');
        Cell('row', 'A+ A:abcd B+ B:12');
        Cell('row', 'A+ A:abcd B+ B:12 A:e');
        Cell('row', 'A+ A:abcd B+ B:123456');
        Cell('row', 'A+ A:abcd B+ B:123456 A:e');
        Cell('row', 'A+ A:abcd B+ A:e');
        Cell('row', 'A+ A:abcd B+ A:e B:12');
        Cell('row', 'A+ A:abcd B+ A:e B:123 A:f B:4');
        Checks.Expect('A+ A:abcd B+', '4:abcd');
        Checks.Expect('A+ A:abcd B+ B:12', '4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:123456', '6:123456');
        Checks.Expect('A+ A:abcd B+ B:123456 A:e', '6:1234e6');
        Checks.Expect('A+ A:abcd B+ A:e', '5:abcde');
        Checks.Expect('A+ A:abcd B+ A:e B:12', '5:12cde');
        Checks.Expect('A+ A:abcd B+ A:e B:123 A:f B:4', '6:1234ef');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_BothCreatedFirst()
    // CLAIM: two OutStreams created on a Blob field of a table row before either writes, used in turns.
    begin
        Initialize();
        Cell('row', 'A+ B+ A:abcd B:12');
        Cell('row', 'A+ B+ B:12 A:abcd');
        Cell('row', 'A+ B+ A:abcd B:12 A:ef');
        Cell('row', 'A+ B+ A:abcd B:12 A:ef B:34');
        Cell('row', 'A+ B+ A:ab B:123456 A:cd');
        Cell('row', 'A+ B+ A:ab B:123456 A:cd B:7');
        Cell('row', 'A+ B+ B:12 A:abcd B:34 A:ef');
        Checks.Expect('A+ B+ A:abcd B:12', '4:12cd');
        Checks.Expect('A+ B+ B:12 A:abcd', '4:abcd');
        Checks.Expect('A+ B+ A:abcd B:12 A:ef', '6:12cdef');
        Checks.Expect('A+ B+ A:abcd B:12 A:ef B:34', '6:1234ef');
        Checks.Expect('A+ B+ A:ab B:123456 A:cd', '6:12cd56');
        Checks.Expect('A+ B+ A:ab B:123456 A:cd B:7', '7:12cd567');
        Checks.Expect('A+ B+ B:12 A:abcd B:34 A:ef', '6:ab34ef');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_ThreeStreamsAndSameVariable()
    // CLAIM: three OutStreams on a Blob field of a table row, and a variable that gets a new OutStream of the same Blob.
    begin
        Initialize();
        Cell('row', 'A+ B+ C+ A:abcdef B:123 C:z A:g B:4 C:y');
        Cell('row', 'A+ A:abcd B+ B:12 C+ C:z A:e B:3 C:y');
        Cell('row', 'A+ A:abcd B+ B:12 B+ B:3 A:e');
        Cell('row', 'A+ A:abcd A+ A:12');
        Cell('row', 'A+ A:abcd A+ A:12 A:34 A:5');
        Cell('row', 'A+ A:abcd A+ B+ B:1 A:23');
        Checks.Expect('A+ B+ C+ A:abcdef B:123 C:z A:g B:4 C:y', '7:zy34efg');
        Checks.Expect('A+ A:abcd B+ B:12 C+ C:z A:e B:3 C:y', '5:zy3de');
        Checks.Expect('A+ A:abcd B+ B:12 B+ B:3 A:e', '5:32cde');
        Checks.Expect('A+ A:abcd A+ A:12', '4:12cd');
        Checks.Expect('A+ A:abcd A+ A:12 A:34 A:5', '5:12345');
        Checks.Expect('A+ A:abcd A+ B+ B:1 A:23', '4:23cd');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_SecondCreatedAfterAWrite()
    // CLAIM: an OutStream created on a Blob field of a temporary record after another one wrote: where each of them writes next.
    begin
        Initialize();
        Cell('temporary', 'A+ A:abcd B+');
        Cell('temporary', 'A+ A:abcd B+ B:12');
        Cell('temporary', 'A+ A:abcd B+ B:12 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:123456');
        Cell('temporary', 'A+ A:abcd B+ B:123456 A:e');
        Cell('temporary', 'A+ A:abcd B+ A:e');
        Cell('temporary', 'A+ A:abcd B+ A:e B:12');
        Cell('temporary', 'A+ A:abcd B+ A:e B:123 A:f B:4');
        Checks.Expect('A+ A:abcd B+', '4:abcd');
        Checks.Expect('A+ A:abcd B+ B:12', '4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:123456', '6:123456');
        Checks.Expect('A+ A:abcd B+ B:123456 A:e', '6:1234e6');
        Checks.Expect('A+ A:abcd B+ A:e', '5:abcde');
        Checks.Expect('A+ A:abcd B+ A:e B:12', '5:12cde');
        Checks.Expect('A+ A:abcd B+ A:e B:123 A:f B:4', '6:1234ef');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_BothCreatedFirst()
    // CLAIM: two OutStreams created on a Blob field of a temporary record before either writes, used in turns.
    begin
        Initialize();
        Cell('temporary', 'A+ B+ A:abcd B:12');
        Cell('temporary', 'A+ B+ B:12 A:abcd');
        Cell('temporary', 'A+ B+ A:abcd B:12 A:ef');
        Cell('temporary', 'A+ B+ A:abcd B:12 A:ef B:34');
        Cell('temporary', 'A+ B+ A:ab B:123456 A:cd');
        Cell('temporary', 'A+ B+ A:ab B:123456 A:cd B:7');
        Cell('temporary', 'A+ B+ B:12 A:abcd B:34 A:ef');
        Checks.Expect('A+ B+ A:abcd B:12', '4:12cd');
        Checks.Expect('A+ B+ B:12 A:abcd', '4:abcd');
        Checks.Expect('A+ B+ A:abcd B:12 A:ef', '6:12cdef');
        Checks.Expect('A+ B+ A:abcd B:12 A:ef B:34', '6:1234ef');
        Checks.Expect('A+ B+ A:ab B:123456 A:cd', '6:12cd56');
        Checks.Expect('A+ B+ A:ab B:123456 A:cd B:7', '7:12cd567');
        Checks.Expect('A+ B+ B:12 A:abcd B:34 A:ef', '6:ab34ef');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_ThreeStreamsAndSameVariable()
    // CLAIM: three OutStreams on a Blob field of a temporary record, and a variable that gets a new OutStream of the same Blob.
    begin
        Initialize();
        Cell('temporary', 'A+ B+ C+ A:abcdef B:123 C:z A:g B:4 C:y');
        Cell('temporary', 'A+ A:abcd B+ B:12 C+ C:z A:e B:3 C:y');
        Cell('temporary', 'A+ A:abcd B+ B:12 B+ B:3 A:e');
        Cell('temporary', 'A+ A:abcd A+ A:12');
        Cell('temporary', 'A+ A:abcd A+ A:12 A:34 A:5');
        Cell('temporary', 'A+ A:abcd A+ B+ B:1 A:23');
        Checks.Expect('A+ B+ C+ A:abcdef B:123 C:z A:g B:4 C:y', '7:zy34efg');
        Checks.Expect('A+ A:abcd B+ B:12 C+ C:z A:e B:3 C:y', '5:zy3de');
        Checks.Expect('A+ A:abcd B+ B:12 B+ B:3 A:e', '5:32cde');
        Checks.Expect('A+ A:abcd A+ A:12', '4:12cd');
        Checks.Expect('A+ A:abcd A+ A:12 A:34 A:5', '5:12345');
        Checks.Expect('A+ A:abcd A+ B+ B:1 A:23', '4:23cd');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_SecondCreatedAfterAWrite()
    // CLAIM: an OutStream created on codeunit "Temp Blob" after another one wrote: where each of them writes next.
    begin
        Initialize();
        Cell('tempblob', 'A+ A:abcd B+');
        Cell('tempblob', 'A+ A:abcd B+ B:12');
        Cell('tempblob', 'A+ A:abcd B+ B:12 A:e');
        Cell('tempblob', 'A+ A:abcd B+ B:123456');
        Cell('tempblob', 'A+ A:abcd B+ B:123456 A:e');
        Cell('tempblob', 'A+ A:abcd B+ A:e');
        Cell('tempblob', 'A+ A:abcd B+ A:e B:12');
        Cell('tempblob', 'A+ A:abcd B+ A:e B:123 A:f B:4');
        Checks.Expect('A+ A:abcd B+', '4:abcd');
        Checks.Expect('A+ A:abcd B+ B:12', '4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:123456', '6:123456');
        Checks.Expect('A+ A:abcd B+ B:123456 A:e', '6:1234e6');
        Checks.Expect('A+ A:abcd B+ A:e', '5:abcde');
        Checks.Expect('A+ A:abcd B+ A:e B:12', '5:12cde');
        Checks.Expect('A+ A:abcd B+ A:e B:123 A:f B:4', '6:1234ef');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_BothCreatedFirst()
    // CLAIM: two OutStreams created on codeunit "Temp Blob" before either writes, used in turns.
    begin
        Initialize();
        Cell('tempblob', 'A+ B+ A:abcd B:12');
        Cell('tempblob', 'A+ B+ B:12 A:abcd');
        Cell('tempblob', 'A+ B+ A:abcd B:12 A:ef');
        Cell('tempblob', 'A+ B+ A:abcd B:12 A:ef B:34');
        Cell('tempblob', 'A+ B+ A:ab B:123456 A:cd');
        Cell('tempblob', 'A+ B+ A:ab B:123456 A:cd B:7');
        Cell('tempblob', 'A+ B+ B:12 A:abcd B:34 A:ef');
        Checks.Expect('A+ B+ A:abcd B:12', '4:12cd');
        Checks.Expect('A+ B+ B:12 A:abcd', '4:abcd');
        Checks.Expect('A+ B+ A:abcd B:12 A:ef', '6:12cdef');
        Checks.Expect('A+ B+ A:abcd B:12 A:ef B:34', '6:1234ef');
        Checks.Expect('A+ B+ A:ab B:123456 A:cd', '6:12cd56');
        Checks.Expect('A+ B+ A:ab B:123456 A:cd B:7', '7:12cd567');
        Checks.Expect('A+ B+ B:12 A:abcd B:34 A:ef', '6:ab34ef');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_ThreeStreamsAndSameVariable()
    // CLAIM: three OutStreams on codeunit "Temp Blob", and a variable that gets a new OutStream of the same Blob.
    begin
        Initialize();
        Cell('tempblob', 'A+ B+ C+ A:abcdef B:123 C:z A:g B:4 C:y');
        Cell('tempblob', 'A+ A:abcd B+ B:12 C+ C:z A:e B:3 C:y');
        Cell('tempblob', 'A+ A:abcd B+ B:12 B+ B:3 A:e');
        Cell('tempblob', 'A+ A:abcd A+ A:12');
        Cell('tempblob', 'A+ A:abcd A+ A:12 A:34 A:5');
        Cell('tempblob', 'A+ A:abcd A+ B+ B:1 A:23');
        Checks.Expect('A+ B+ C+ A:abcdef B:123 C:z A:g B:4 C:y', '7:zy34efg');
        Checks.Expect('A+ A:abcd B+ B:12 C+ C:z A:e B:3 C:y', '5:zy3de');
        Checks.Expect('A+ A:abcd B+ B:12 B+ B:3 A:e', '5:32cde');
        Checks.Expect('A+ A:abcd A+ A:12', '4:12cd');
        Checks.Expect('A+ A:abcd A+ A:12 A:34 A:5', '5:12345');
        Checks.Expect('A+ A:abcd A+ B+ B:1 A:23', '4:23cd');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_AssignedVariable()
    // CLAIM: an OutStream variable assigned to another one, and one handed to a procedure as a var and as a value parameter, on a Blob field of a table row.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd B=A B:12');
        Cell('row', 'A+ A:abcd B=A B:12 A:e');
        Cell('row', 'A+ B=A A:ab B:cd A:ef');
        Cell('row', 'A+ B=A B:ab A:cd');
        Cell('row', 'A+ A:ab B+ B:1 C=A C:z A:y B:2');
        Cell('row', 'A+ A:ab B=A A+ A:1 B:z');
        Cell('row', 'A+ A:ab B+ B:1 B- A:c');
        Cell('row', 'A+ A:abcd B+ B:1 B=A B:z A:y');
        Cell('row', 'A+ A(ab A(cd A:e');
        Cell('row', 'A+ A)ab A)cd A:e');
        Cell('row', 'A+ A:abcd B+ B(12 A)e B)3 A(f');
        Checks.Expect('A+ A:abcd B=A B:12', '6:abcd12');
        Checks.Expect('A+ A:abcd B=A B:12 A:e', '7:abcd12e');
        Checks.Expect('A+ B=A A:ab B:cd A:ef', '6:abcdef');
        Checks.Expect('A+ B=A B:ab A:cd', '4:abcd');
        Checks.Expect('A+ A:ab B+ B:1 C=A C:z A:y B:2', '4:12zy');
        Checks.Expect('A+ A:ab B=A A+ A:1 B:z', '3:1bz');
        Checks.Expect('A+ A:ab B+ B:1 B- A:c', '3:1bc');
        Checks.Expect('A+ A:abcd B+ B:1 B=A B:z A:y', '6:1bcdzy');
        Checks.Expect('A+ A(ab A(cd A:e', '5:abcde');
        Checks.Expect('A+ A)ab A)cd A:e', '5:abcde');
        Checks.Expect('A+ A:abcd B+ B(12 A)e B)3 A(f', '6:123def');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_ExistingContent()
    // CLAIM: OutStreams created on a Blob field of a table row that holds a text already.
    begin
        Initialize();
        Cell('row', 'fill A+');
        Cell('row', 'fill A+ A:ab');
        Cell('row', 'fill A+ A:ab B+ B:1');
        Cell('row', 'fill A+ B+ A:ab B:1 A:c B:2');
        Cell('row', 'fill A+ A:0123456789 B+ B:x A:y');
        Cell('row', 'fill A+ A:ab clear B+ B:1 A:c');
        Checks.Expect('fill A+', '8:ABCDEFGH');
        Checks.Expect('fill A+ A:ab', '8:abCDEFGH');
        Checks.Expect('fill A+ A:ab B+ B:1', '8:1bCDEFGH');
        Checks.Expect('fill A+ B+ A:ab B:1 A:c B:2', '8:12cDEFGH');
        Checks.Expect('fill A+ A:0123456789 B+ B:x A:y', '11:x123456789y');
        Checks.Expect('fill A+ A:ab clear B+ B:1 A:c', '3:1bc');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_AssignedVariable()
    // CLAIM: an OutStream variable assigned to another one, and one handed to a procedure as a var and as a value parameter, on a Blob field of a temporary record.
    begin
        Initialize();
        Cell('temporary', 'A+ A:abcd B=A B:12');
        Cell('temporary', 'A+ A:abcd B=A B:12 A:e');
        Cell('temporary', 'A+ B=A A:ab B:cd A:ef');
        Cell('temporary', 'A+ B=A B:ab A:cd');
        Cell('temporary', 'A+ A:ab B+ B:1 C=A C:z A:y B:2');
        Cell('temporary', 'A+ A:ab B=A A+ A:1 B:z');
        Cell('temporary', 'A+ A:ab B+ B:1 B- A:c');
        Cell('temporary', 'A+ A:abcd B+ B:1 B=A B:z A:y');
        Cell('temporary', 'A+ A(ab A(cd A:e');
        Cell('temporary', 'A+ A)ab A)cd A:e');
        Cell('temporary', 'A+ A:abcd B+ B(12 A)e B)3 A(f');
        Checks.Expect('A+ A:abcd B=A B:12', '6:abcd12');
        Checks.Expect('A+ A:abcd B=A B:12 A:e', '7:abcd12e');
        Checks.Expect('A+ B=A A:ab B:cd A:ef', '6:abcdef');
        Checks.Expect('A+ B=A B:ab A:cd', '4:abcd');
        Checks.Expect('A+ A:ab B+ B:1 C=A C:z A:y B:2', '4:12zy');
        Checks.Expect('A+ A:ab B=A A+ A:1 B:z', '3:1bz');
        Checks.Expect('A+ A:ab B+ B:1 B- A:c', '3:1bc');
        Checks.Expect('A+ A:abcd B+ B:1 B=A B:z A:y', '6:1bcdzy');
        Checks.Expect('A+ A(ab A(cd A:e', '5:abcde');
        Checks.Expect('A+ A)ab A)cd A:e', '5:abcde');
        Checks.Expect('A+ A:abcd B+ B(12 A)e B)3 A(f', '6:123def');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_ExistingContent()
    // CLAIM: OutStreams created on a Blob field of a temporary record that holds a text already.
    begin
        Initialize();
        Cell('temporary', 'fill A+');
        Cell('temporary', 'fill A+ A:ab');
        Cell('temporary', 'fill A+ A:ab B+ B:1');
        Cell('temporary', 'fill A+ B+ A:ab B:1 A:c B:2');
        Cell('temporary', 'fill A+ A:0123456789 B+ B:x A:y');
        Cell('temporary', 'fill A+ A:ab clear B+ B:1 A:c');
        Checks.Expect('fill A+', '8:ABCDEFGH');
        Checks.Expect('fill A+ A:ab', '8:abCDEFGH');
        Checks.Expect('fill A+ A:ab B+ B:1', '8:1bCDEFGH');
        Checks.Expect('fill A+ B+ A:ab B:1 A:c B:2', '8:12cDEFGH');
        Checks.Expect('fill A+ A:0123456789 B+ B:x A:y', '11:x123456789y');
        Checks.Expect('fill A+ A:ab clear B+ B:1 A:c', '3:1bc');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_AssignedVariable()
    // CLAIM: an OutStream variable assigned to another one, and one handed to a procedure as a var and as a value parameter, on codeunit "Temp Blob".
    begin
        Initialize();
        Cell('tempblob', 'A+ A:abcd B=A B:12');
        Cell('tempblob', 'A+ A:abcd B=A B:12 A:e');
        Cell('tempblob', 'A+ B=A A:ab B:cd A:ef');
        Cell('tempblob', 'A+ B=A B:ab A:cd');
        Cell('tempblob', 'A+ A:ab B+ B:1 C=A C:z A:y B:2');
        Cell('tempblob', 'A+ A:ab B=A A+ A:1 B:z');
        Cell('tempblob', 'A+ A:ab B+ B:1 B- A:c');
        Cell('tempblob', 'A+ A:abcd B+ B:1 B=A B:z A:y');
        Cell('tempblob', 'A+ A(ab A(cd A:e');
        Cell('tempblob', 'A+ A)ab A)cd A:e');
        Cell('tempblob', 'A+ A:abcd B+ B(12 A)e B)3 A(f');
        Checks.Expect('A+ A:abcd B=A B:12', '6:abcd12');
        Checks.Expect('A+ A:abcd B=A B:12 A:e', '7:abcd12e');
        Checks.Expect('A+ B=A A:ab B:cd A:ef', '6:abcdef');
        Checks.Expect('A+ B=A B:ab A:cd', '4:abcd');
        Checks.Expect('A+ A:ab B+ B:1 C=A C:z A:y B:2', '4:12zy');
        Checks.Expect('A+ A:ab B=A A+ A:1 B:z', '3:1bz');
        Checks.Expect('A+ A:ab B+ B:1 B- A:c', '3:1bc');
        Checks.Expect('A+ A:abcd B+ B:1 B=A B:z A:y', '6:1bcdzy');
        Checks.Expect('A+ A(ab A(cd A:e', '5:abcde');
        Checks.Expect('A+ A)ab A)cd A:e', '5:abcde');
        Checks.Expect('A+ A:abcd B+ B(12 A)e B)3 A(f', '6:123def');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_ExistingContent()
    // CLAIM: OutStreams created on codeunit "Temp Blob" that holds a text already.
    begin
        Initialize();
        Cell('tempblob', 'fill A+');
        Cell('tempblob', 'fill A+ A:ab');
        Cell('tempblob', 'fill A+ A:ab B+ B:1');
        Cell('tempblob', 'fill A+ B+ A:ab B:1 A:c B:2');
        Cell('tempblob', 'fill A+ A:0123456789 B+ B:x A:y');
        Cell('tempblob', 'fill A+ A:ab clear B+ B:1 A:c');
        Checks.Expect('fill A+', '8:ABCDEFGH');
        Checks.Expect('fill A+ A:ab', '8:abCDEFGH');
        Checks.Expect('fill A+ A:ab B+ B:1', '8:1bCDEFGH');
        Checks.Expect('fill A+ B+ A:ab B:1 A:c B:2', '8:12cDEFGH');
        Checks.Expect('fill A+ A:0123456789 B+ B:x A:y', '11:x123456789y');
        Checks.Expect('fill A+ A:ab clear B+ B:1 A:c', '1:1');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_StoredContent()
    // CLAIM: OutStreams created on a Blob field whose content was stored with Modify and loaded again with Get, with and without CalcFields.
    begin
        Initialize();
        Cell('row', 'fill modify get A+ A:ab');
        Cell('row', 'fill modify get A+ A:ab B+ B:1 A:c');
        Cell('row', 'fill modify get A+ B+ A:ab B:1 A:c B:2');
        Cell('row', 'fill modify get calc A+ A:ab');
        Cell('row', 'fill modify get calc A+ A:ab B+ B:1 A:c');
        Cell('row', 'fill modify get calc A+ B+ A:ab B:1 A:c B:2');
        Checks.Expect('fill modify get A+ A:ab', '2:ab');
        Checks.Expect('fill modify get A+ A:ab B+ B:1 A:c', '3:1bc');
        Checks.Expect('fill modify get A+ B+ A:ab B:1 A:c B:2', '3:12c');
        Checks.Expect('fill modify get calc A+ A:ab', '8:abCDEFGH');
        Checks.Expect('fill modify get calc A+ A:ab B+ B:1 A:c', '8:1bcDEFGH');
        Checks.Expect('fill modify get calc A+ B+ A:ab B:1 A:c B:2', '8:12cDEFGH');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Encodings_FirstUtf8()
    // CLAIM: the first OutStream is a Utf8 stream, the second one of each encoding; each writes in its own encoding, and where.
    begin
        Initialize();
        Cell('row', 'A+u A:aéb B+u B:ä A:z');
        Cell('row', 'A+u B+u A:aéb B:ä A:z B:ö');
        Cell('row', 'A+u A:aéb B+w B:ä A:z');
        Cell('row', 'A+u B+w A:aéb B:ä A:z B:ö');
        Cell('row', 'A+u A:aéb B+x B:ä A:z');
        Cell('row', 'A+u B+x A:aéb B:ä A:z B:ö');
        Cell('row', 'A+u A:aéb B+d B:ä A:z');
        Cell('row', 'A+u B+d A:aéb B:ä A:z B:ö');
        Checks.Expect('A+u A:aéb B+u B:ä A:z', '5:<C3><A4><A9>bz');
        Checks.Expect('A+u B+u A:aéb B:ä A:z B:ö', '5:<C3><A4><C3><B6>z');
        Checks.Expect('A+u A:aéb B+w B:ä A:z', '5:<E4><00><A9>bz');
        Checks.Expect('A+u B+w A:aéb B:ä A:z B:ö', '5:<E4><00><F6><00>z');
        Checks.Expect('A+u A:aéb B+x B:ä A:z', '5:<E4><C3><A9>bz');
        Checks.Expect('A+u B+x A:aéb B:ä A:z B:ö', '5:<E4><F6><A9>bz');
        Checks.Expect('A+u A:aéb B+d B:ä A:z', '5:<84><C3><A9>bz');
        Checks.Expect('A+u B+d A:aéb B:ä A:z B:ö', '5:<84><94><A9>bz');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Encodings_FirstUtf16()
    // CLAIM: the first OutStream is a Utf16 stream, the second one of each encoding; each writes in its own encoding, and where.
    begin
        Initialize();
        Cell('row', 'A+w A:aéb B+u B:ä A:z');
        Cell('row', 'A+w B+u A:aéb B:ä A:z B:ö');
        Cell('row', 'A+w A:aéb B+w B:ä A:z');
        Cell('row', 'A+w B+w A:aéb B:ä A:z B:ö');
        Cell('row', 'A+w A:aéb B+x B:ä A:z');
        Cell('row', 'A+w B+x A:aéb B:ä A:z B:ö');
        Cell('row', 'A+w A:aéb B+d B:ä A:z');
        Cell('row', 'A+w B+d A:aéb B:ä A:z B:ö');
        Checks.Expect('A+w A:aéb B+u B:ä A:z', '8:<C3><A4><E9><00>b<00>z<00>');
        Checks.Expect('A+w B+u A:aéb B:ä A:z B:ö', '8:<C3><A4><C3><B6>b<00>z<00>');
        Checks.Expect('A+w A:aéb B+w B:ä A:z', '8:<E4><00><E9><00>b<00>z<00>');
        Checks.Expect('A+w B+w A:aéb B:ä A:z B:ö', '8:<E4><00><F6><00>b<00>z<00>');
        Checks.Expect('A+w A:aéb B+x B:ä A:z', '8:<E4><00><E9><00>b<00>z<00>');
        Checks.Expect('A+w B+x A:aéb B:ä A:z B:ö', '8:<E4><F6><E9><00>b<00>z<00>');
        Checks.Expect('A+w A:aéb B+d B:ä A:z', '8:<84><00><E9><00>b<00>z<00>');
        Checks.Expect('A+w B+d A:aéb B:ä A:z B:ö', '8:<84><94><E9><00>b<00>z<00>');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Encodings_FirstWindows()
    // CLAIM: the first OutStream is a Windows stream, the second one of each encoding; each writes in its own encoding, and where.
    begin
        Initialize();
        Cell('row', 'A+x A:aéb B+u B:ä A:z');
        Cell('row', 'A+x B+u A:aéb B:ä A:z B:ö');
        Cell('row', 'A+x A:aéb B+w B:ä A:z');
        Cell('row', 'A+x B+w A:aéb B:ä A:z B:ö');
        Cell('row', 'A+x A:aéb B+x B:ä A:z');
        Cell('row', 'A+x B+x A:aéb B:ä A:z B:ö');
        Cell('row', 'A+x A:aéb B+d B:ä A:z');
        Cell('row', 'A+x B+d A:aéb B:ä A:z B:ö');
        Checks.Expect('A+x A:aéb B+u B:ä A:z', '4:<C3><A4>bz');
        Checks.Expect('A+x B+u A:aéb B:ä A:z B:ö', '4:<C3><A4><C3><B6>');
        Checks.Expect('A+x A:aéb B+w B:ä A:z', '4:<E4><00>bz');
        Checks.Expect('A+x B+w A:aéb B:ä A:z B:ö', '4:<E4><00><F6><00>');
        Checks.Expect('A+x A:aéb B+x B:ä A:z', '4:<E4><E9>bz');
        Checks.Expect('A+x B+x A:aéb B:ä A:z B:ö', '4:<E4><F6>bz');
        Checks.Expect('A+x A:aéb B+d B:ä A:z', '4:<84><E9>bz');
        Checks.Expect('A+x B+d A:aéb B:ä A:z B:ö', '4:<84><94>bz');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Encodings_FirstMsDos()
    // CLAIM: the first OutStream is a MsDos stream, the second one of each encoding; each writes in its own encoding, and where.
    begin
        Initialize();
        Cell('row', 'A+d A:aéb B+u B:ä A:z');
        Cell('row', 'A+d B+u A:aéb B:ä A:z B:ö');
        Cell('row', 'A+d A:aéb B+w B:ä A:z');
        Cell('row', 'A+d B+w A:aéb B:ä A:z B:ö');
        Cell('row', 'A+d A:aéb B+x B:ä A:z');
        Cell('row', 'A+d B+x A:aéb B:ä A:z B:ö');
        Cell('row', 'A+d A:aéb B+d B:ä A:z');
        Cell('row', 'A+d B+d A:aéb B:ä A:z B:ö');
        Checks.Expect('A+d A:aéb B+u B:ä A:z', '4:<C3><A4>bz');
        Checks.Expect('A+d B+u A:aéb B:ä A:z B:ö', '4:<C3><A4><C3><B6>');
        Checks.Expect('A+d A:aéb B+w B:ä A:z', '4:<E4><00>bz');
        Checks.Expect('A+d B+w A:aéb B:ä A:z B:ö', '4:<E4><00><F6><00>');
        Checks.Expect('A+d A:aéb B+x B:ä A:z', '4:<E4><82>bz');
        Checks.Expect('A+d B+x A:aéb B:ä A:z B:ö', '4:<E4><F6>bz');
        Checks.Expect('A+d A:aéb B+d B:ä A:z', '4:<84><82>bz');
        Checks.Expect('A+d B+d A:aéb B:ä A:z B:ö', '4:<84><94>bz');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Writers_SecondWritesOnce()
    // CLAIM: every other writer on a second OutStream, then WriteText on the first one.
    begin
        Initialize();
        Cell('row', 'A+ A:abcdefgh B+ B!emptytext A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!line A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!writetextlength A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!write A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!writelength A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!writeempty A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!integer A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!char A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!bigtext A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!copy A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!copylength A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!copyempty A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!json A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!xml A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!used A:z');
        Checks.Expect('A+ A:abcdefgh B+ B!emptytext A:z', '9:abcdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!line A:z', '9:<0D><0A>cdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!writetextlength A:z', '9:pqcdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!write A:z', '9:pq<00>defghz');
        Checks.Expect('A+ A:abcdefgh B+ B!writelength A:z', '9:pq<00>defghz');
        Checks.Expect('A+ A:abcdefgh B+ B!writeempty A:z', '9:<00>bcdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!integer A:z', '9:2222efghz');
        Checks.Expect('A+ A:abcdefgh B+ B!char A:z', '9:#bcdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!bigtext A:z', '9:pqrdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!copy A:z', '9:pqrsefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!copylength A:z', '9:pqcdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!copyempty A:z', '9:abcdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!json A:z', '9:{"p":1}hz');
        Checks.Expect('A+ A:abcdefgh B+ B!xml A:z', '48:<EF><BB><BF><?xmlzversion="1.0"<20>encoding="utf-8"?><0D><0A><p<20>/>');
        Checks.Expect('A+ A:abcdefgh B+ B!used A:z', '9:pqcdefghz');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Writers_SecondGoesOn()
    // CLAIM: every other writer on a second OutStream, then WriteText on the same one.
    begin
        Initialize();
        Cell('row', 'A+ A:abcdefgh B+ B!emptytext B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!line B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!writetextlength B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!write B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!writelength B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!writeempty B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!integer B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!char B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!bigtext B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!copy B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!copylength B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!copyempty B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!json B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!xml B:3 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!used B:3 A:z');
        Checks.Expect('A+ A:abcdefgh B+ B!emptytext B:3 A:z', '9:3bcdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!line B:3 A:z', '9:<0D><0A>3defghz');
        Checks.Expect('A+ A:abcdefgh B+ B!writetextlength B:3 A:z', '9:pq3defghz');
        Checks.Expect('A+ A:abcdefgh B+ B!write B:3 A:z', '9:pq<00>3efghz');
        Checks.Expect('A+ A:abcdefgh B+ B!writelength B:3 A:z', '9:pq<00>3efghz');
        Checks.Expect('A+ A:abcdefgh B+ B!writeempty B:3 A:z', '9:<00>3cdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!integer B:3 A:z', '9:22223fghz');
        Checks.Expect('A+ A:abcdefgh B+ B!char B:3 A:z', '9:#3cdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!bigtext B:3 A:z', '9:pqr3efghz');
        Checks.Expect('A+ A:abcdefgh B+ B!copy B:3 A:z', '9:pqrs3fghz');
        Checks.Expect('A+ A:abcdefgh B+ B!copylength B:3 A:z', '9:pq3defghz');
        Checks.Expect('A+ A:abcdefgh B+ B!copyempty B:3 A:z', '9:3bcdefghz');
        Checks.Expect('A+ A:abcdefgh B+ B!json B:3 A:z', '9:3"p":1}hz');
        Checks.Expect('A+ A:abcdefgh B+ B!xml B:3 A:z', '48:3<BB><BF><?xmlzversion="1.0"<20>encoding="utf-8"?><0D><0A><p<20>/>');
        Checks.Expect('A+ A:abcdefgh B+ B!used B:3 A:z', '9:pq3defghz');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Writers_FirstGoesOn()
    // CLAIM: every other writer on the first OutStream after a second one wrote.
    begin
        Initialize();
        Cell('row', 'A+ A:ab B+ B:1 A!emptytext B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!line B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!writetextlength B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!write B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!writelength B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!writeempty B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!integer B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!char B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!bigtext B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!copy B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!copylength B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!copyempty B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!json B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!xml B:2 A:z');
        Cell('row', 'A+ A:ab B+ B:1 A!used B:2 A:z');
        Checks.Expect('A+ A:ab B+ B:1 A!emptytext B:2 A:z', '3:12z');
        Checks.Expect('A+ A:ab B+ B:1 A!line B:2 A:z', '5:12<0D><0A>z');
        Checks.Expect('A+ A:ab B+ B:1 A!writetextlength B:2 A:z', '5:12pqz');
        Checks.Expect('A+ A:ab B+ B:1 A!write B:2 A:z', '6:12pq<00>z');
        Checks.Expect('A+ A:ab B+ B:1 A!writelength B:2 A:z', '6:12pq<00>z');
        Checks.Expect('A+ A:ab B+ B:1 A!writeempty B:2 A:z', '4:12<00>z');
        Checks.Expect('A+ A:ab B+ B:1 A!integer B:2 A:z', '7:122222z');
        Checks.Expect('A+ A:ab B+ B:1 A!char B:2 A:z', '4:12#z');
        Checks.Expect('A+ A:ab B+ B:1 A!bigtext B:2 A:z', '6:12pqrz');
        Checks.Expect('A+ A:ab B+ B:1 A!copy B:2 A:z', '7:12pqrsz');
        Checks.Expect('A+ A:ab B+ B:1 A!copylength B:2 A:z', '5:12pqz');
        Checks.Expect('A+ A:ab B+ B:1 A!copyempty B:2 A:z', '3:12z');
        Checks.Expect('A+ A:ab B+ B:1 A!json B:2 A:z', '9:12z"p":1}');
        Checks.Expect('A+ A:ab B+ B:1 A!xml B:2 A:z', '47:12z?xml<20>version="1.0"<20>encoding="utf-8"?><0D><0A><p<20>/>');
        Checks.Expect('A+ A:ab B+ B:1 A!used B:2 A:z', '5:12pqz');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Writers_TempBlob()
    // CLAIM: every other writer on two OutStreams of codeunit "Temp Blob".
    begin
        Initialize();
        Cell('tempblob', 'A+ A:abcdefgh B+ B!emptytext A!emptytext B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!line A!line B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!writetextlength A!writetextlength B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!write A!write B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!writelength A!writelength B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!writeempty A!writeempty B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!integer A!integer B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!char A!char B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!bigtext A!bigtext B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!copy A!copy B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!copylength A!copylength B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!copyempty A!copyempty B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!json A!json B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!xml A!xml B:3');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!used A!used B:3');
        Checks.Expect('A+ A:abcdefgh B+ B!emptytext A!emptytext B:3', '8:3bcdefgh');
        Checks.Expect('A+ A:abcdefgh B+ B!line A!line B:3', '10:<0D><0A>3defgh<0D><0A>');
        Checks.Expect('A+ A:abcdefgh B+ B!writetextlength A!writetextlength B:3', '10:pq3defghpq');
        Checks.Expect('A+ A:abcdefgh B+ B!write A!write B:3', '11:pq<00>3efghpq<00>');
        Checks.Expect('A+ A:abcdefgh B+ B!writelength A!writelength B:3', '11:pq<00>3efghpq<00>');
        Checks.Expect('A+ A:abcdefgh B+ B!writeempty A!writeempty B:3', '9:<00>3cdefgh<00>');
        Checks.Expect('A+ A:abcdefgh B+ B!integer A!integer B:3', '12:22223fgh2222');
        Checks.Expect('A+ A:abcdefgh B+ B!char A!char B:3', '9:#3cdefgh#');
        Checks.Expect('A+ A:abcdefgh B+ B!bigtext A!bigtext B:3', '11:pqr3efghpqr');
        Checks.Expect('A+ A:abcdefgh B+ B!copy A!copy B:3', '12:pqrs3fghpqrs');
        Checks.Expect('A+ A:abcdefgh B+ B!copylength A!copylength B:3', '10:pq3defghpq');
        Checks.Expect('A+ A:abcdefgh B+ B!copyempty A!copyempty B:3', '8:3bcdefgh');
        Checks.Expect('A+ A:abcdefgh B+ B!json A!json B:3', '15:3"p":1}h{"p":1}');
        Checks.Expect('A+ A:abcdefgh B+ B!xml A!xml B:3', '53:3<BB><BF><?xml<?xml<20>version="1.0"<20>encoding="utf-8"?><0D><0A><p<20>/>');
        Checks.Expect('A+ A:abcdefgh B+ B!used A!used B:3', '10:pq3defghpq');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_StepBetween_FirstGoesOn()
    // CLAIM: a step on the record between two writes, two OutStreams open on a Blob field of a table row; the first one writes next.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd B+ B:12 clear A:e');
        Cell('row', 'A+ A:abcd B+ B:12 modify A:e');
        Cell('row', 'A+ A:abcd B+ B:12 modify get calc A:e');
        Cell('row', 'A+ A:abcd B+ B:12 calc A:e');
        Cell('row', 'A+ A:abcd B+ B:12 init A:e');
        Cell('row', 'A+ A:abcd B+ B:12 assign A:e');
        Cell('row', 'A+ A:abcd B+ B:12 copyrow A:e');
        Cell('row', 'A+ A:abcd B+ B:12 self A:e');
        Cell('row', 'A+ A:abcd B+ B:12 hasvalue A:e');
        Cell('row', 'A+ A:abcd B+ B:12 length A:e');
        Checks.Expect('A+ A:abcd B+ B:12 clear A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 modify A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 modify get calc A:e', '4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 calc A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 init A:e', '0:');
        Checks.Expect('A+ A:abcd B+ B:12 assign A:e', '5:othee');
        Checks.Expect('A+ A:abcd B+ B:12 copyrow A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 self A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 hasvalue A:e', '[Yes] 5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 length A:e', '[4] 5:12cde');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_StepBetween_SecondGoesOn()
    // CLAIM: a step on the record between two writes, two OutStreams open on a Blob field of a table row; the second one writes next.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd B+ B:12 clear B:3 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 modify B:3 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 modify get calc B:3 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 calc B:3 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 init B:3 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 assign B:3 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 copyrow B:3 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 self B:3 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 hasvalue B:3 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 length B:3 A:e');
        Checks.Expect('A+ A:abcd B+ B:12 clear B:3 A:e', '5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 modify B:3 A:e', '5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 modify get calc B:3 A:e', '4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 calc B:3 A:e', '5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 init B:3 A:e', '0:');
        Checks.Expect('A+ A:abcd B+ B:12 assign B:3 A:e', '5:ot3ee');
        Checks.Expect('A+ A:abcd B+ B:12 copyrow B:3 A:e', '5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 self B:3 A:e', '5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 hasvalue B:3 A:e', '[Yes] 5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 length B:3 A:e', '[4] 5:123de');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_StepThenSecondCreated()
    // CLAIM: a step on the record after a write, then a second OutStream on a Blob field of a table row.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd clear B+ B:1 A:e');
        Cell('row', 'A+ A:abcd modify B+ B:1 A:e');
        Cell('row', 'A+ A:abcd modify get calc B+ B:1 A:e');
        Cell('row', 'A+ A:abcd calc B+ B:1 A:e');
        Cell('row', 'A+ A:abcd init B+ B:1 A:e');
        Cell('row', 'A+ A:abcd assign B+ B:1 A:e');
        Cell('row', 'A+ A:abcd copyrow B+ B:1 A:e');
        Cell('row', 'A+ A:abcd self B+ B:1 A:e');
        Cell('row', 'A+ A:abcd hasvalue B+ B:1 A:e');
        Cell('row', 'A+ A:abcd length B+ B:1 A:e');
        Checks.Expect('A+ A:abcd clear B+ B:1 A:e', '5:1bcde');
        Checks.Expect('A+ A:abcd modify B+ B:1 A:e', '5:1bcde');
        Checks.Expect('A+ A:abcd modify get calc B+ B:1 A:e', '4:1bcd');
        Checks.Expect('A+ A:abcd calc B+ B:1 A:e', '5:1bcde');
        Checks.Expect('A+ A:abcd init B+ B:1 A:e', '1:1');
        Checks.Expect('A+ A:abcd assign B+ B:1 A:e', '5:1thee');
        Checks.Expect('A+ A:abcd copyrow B+ B:1 A:e', '5:1bcde');
        Checks.Expect('A+ A:abcd self B+ B:1 A:e', '5:1bcde');
        Checks.Expect('A+ A:abcd hasvalue B+ B:1 A:e', '[Yes] 5:1bcde');
        Checks.Expect('A+ A:abcd length B+ B:1 A:e', '[4] 5:1bcde');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_StepBetween_FirstGoesOn()
    // CLAIM: a step on the record between two writes, two OutStreams open on a Blob field of a temporary record; the first one writes next.
    begin
        Initialize();
        Cell('temporary', 'A+ A:abcd B+ B:12 clear A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 modify A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 modify get calc A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 calc A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 init A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 assign A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 copyrow A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 self A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 hasvalue A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 length A:e');
        Checks.Expect('A+ A:abcd B+ B:12 clear A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 modify A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 modify get calc A:e', '4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 calc A:e', '4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 init A:e', '0:');
        Checks.Expect('A+ A:abcd B+ B:12 assign A:e', '5:othee');
        Checks.Expect('A+ A:abcd B+ B:12 copyrow A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 self A:e', '5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 hasvalue A:e', '[Yes] 5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 length A:e', '[4] 5:12cde');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_StepBetween_SecondGoesOn()
    // CLAIM: a step on the record between two writes, two OutStreams open on a Blob field of a temporary record; the second one writes next.
    begin
        Initialize();
        Cell('temporary', 'A+ A:abcd B+ B:12 clear B:3 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 modify B:3 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 modify get calc B:3 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 calc B:3 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 init B:3 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 assign B:3 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 copyrow B:3 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 self B:3 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 hasvalue B:3 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 length B:3 A:e');
        Checks.Expect('A+ A:abcd B+ B:12 clear B:3 A:e', '5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 modify B:3 A:e', '5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 modify get calc B:3 A:e', '4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 calc B:3 A:e', '4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 init B:3 A:e', '0:');
        Checks.Expect('A+ A:abcd B+ B:12 assign B:3 A:e', '5:ot3ee');
        Checks.Expect('A+ A:abcd B+ B:12 copyrow B:3 A:e', '5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 self B:3 A:e', '5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 hasvalue B:3 A:e', '[Yes] 5:123de');
        Checks.Expect('A+ A:abcd B+ B:12 length B:3 A:e', '[4] 5:123de');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_StepThenSecondCreated()
    // CLAIM: a step on the record after a write, then a second OutStream on a Blob field of a temporary record.
    begin
        Initialize();
        Cell('temporary', 'A+ A:abcd clear B+ B:1 A:e');
        Cell('temporary', 'A+ A:abcd modify B+ B:1 A:e');
        Cell('temporary', 'A+ A:abcd modify get calc B+ B:1 A:e');
        Cell('temporary', 'A+ A:abcd calc B+ B:1 A:e');
        Cell('temporary', 'A+ A:abcd init B+ B:1 A:e');
        Cell('temporary', 'A+ A:abcd assign B+ B:1 A:e');
        Cell('temporary', 'A+ A:abcd copyrow B+ B:1 A:e');
        Cell('temporary', 'A+ A:abcd self B+ B:1 A:e');
        Cell('temporary', 'A+ A:abcd hasvalue B+ B:1 A:e');
        Cell('temporary', 'A+ A:abcd length B+ B:1 A:e');
        Checks.Expect('A+ A:abcd clear B+ B:1 A:e', '5:1bcde');
        Checks.Expect('A+ A:abcd modify B+ B:1 A:e', '5:1bcde');
        Checks.Expect('A+ A:abcd modify get calc B+ B:1 A:e', '4:1bcd');
        Checks.Expect('A+ A:abcd calc B+ B:1 A:e', '4:1bcd');
        Checks.Expect('A+ A:abcd init B+ B:1 A:e', '1:1');
        Checks.Expect('A+ A:abcd assign B+ B:1 A:e', '5:1thee');
        Checks.Expect('A+ A:abcd copyrow B+ B:1 A:e', '5:1bcde');
        Checks.Expect('A+ A:abcd self B+ B:1 A:e', '5:1bcde');
        Checks.Expect('A+ A:abcd hasvalue B+ B:1 A:e', '[Yes] 5:1bcde');
        Checks.Expect('A+ A:abcd length B+ B:1 A:e', '[4] 5:1bcde');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_StepBetween()
    // CLAIM: Clear, FromRecord and Length of codeunit "Temp Blob" between writes of two OutStreams.
    begin
        Initialize();
        Cell('tempblob', 'A+ A:abcd B+ B:12 clear A:e');
        Cell('tempblob', 'A+ A:abcd B+ B:12 clear B:3 A:e');
        Cell('tempblob', 'A+ A:abcd clear B+ B:1 A:e');
        Cell('tempblob', 'A+ A:abcd B+ B:12 assign A:e');
        Cell('tempblob', 'A+ A:abcd B+ B:12 assign B:3 A:e');
        Cell('tempblob', 'A+ A:abcd assign B+ B:1 A:e');
        Cell('tempblob', 'A+ A:abcd B+ B:12 length A:e');
        Cell('tempblob', 'A+ A:abcd B+ B:12 length B:3 A:e');
        Cell('tempblob', 'A+ A:abcd length B+ B:1 A:e');
        Checks.Expect('A+ A:abcd B+ B:12 clear A:e', '0:');
        Checks.Expect('A+ A:abcd B+ B:12 clear B:3 A:e', '0:');
        Checks.Expect('A+ A:abcd clear B+ B:1 A:e', '1:1');
        Checks.Expect('A+ A:abcd B+ B:12 assign A:e', '5:othee');
        Checks.Expect('A+ A:abcd B+ B:12 assign B:3 A:e', '5:ot3ee');
        Checks.Expect('A+ A:abcd assign B+ B:1 A:e', '5:1thee');
        Checks.Expect('A+ A:abcd B+ B:12 length A:e', '[4] 5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 length B:3 A:e', '[4] 5:123de');
        Checks.Expect('A+ A:abcd length B+ B:1 A:e', '[4] 5:1bcde');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_WhatModifyStores()
    // CLAIM: what Modify stores of two OutStreams, and a write after it.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd B+ B:12 modify stored');
        Cell('row', 'A+ A:abcd B+ B:12 modify A:e stored');
        Cell('row', 'A+ A:abcd B+ B:12 modify A:e modify stored');
        Cell('row', 'A+ A:abcd modify B+ B:12 modify A:e B:3 modify stored');
        Checks.Expect('A+ A:abcd B+ B:12 modify stored', '[stored 4:12cd] 4:12cd');
        Checks.Expect('A+ A:abcd B+ B:12 modify A:e stored', '[stored 4:12cd] 5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 modify A:e modify stored', '[stored 5:12cde] 5:12cde');
        Checks.Expect('A+ A:abcd modify B+ B:12 modify A:e B:3 modify stored', '[stored 5:123de] 5:123de');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_ReaderBetween()
    // CLAIM: an InStream of a Blob field of a table row that reads between the writes of two OutStreams, and its Length.
    begin
        Initialize();
        Cell('row', 'A+ B+ R+ A:abcd R2 B:12 R2 A:e');
        Cell('row', 'A+ A:abcd B+ R+ R2 B:12 R2 A:e');
        Cell('row', 'A+ A:abcd B+ B:12 R+ R2 A:efgh R2 R2');
        Cell('row', 'A+ A:abcdef R+ R2 B+ B:12 R2 A:g R2');
        Cell('row', 'A+ A:abcd B+ length B:123456 length A:e length');
        Checks.Expect('A+ B+ R+ A:abcd R2 B:12 R2 A:e', '[ab] [cd] 5:12cde');
        Checks.Expect('A+ A:abcd B+ R+ R2 B:12 R2 A:e', '[ab] [cd] 5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 R+ R2 A:efgh R2 R2', '[12] [cd] [ef] 8:12cdefgh');
        Checks.Expect('A+ A:abcdef R+ R2 B+ B:12 R2 A:g R2', '[ab] [cd] [ef] 7:12cdefg');
        Checks.Expect('A+ A:abcd B+ length B:123456 length A:e length', '[4] [6] [6] 6:1234e6');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_ReaderBetween()
    // CLAIM: an InStream of a Blob field of a temporary record that reads between the writes of two OutStreams, and its Length.
    begin
        Initialize();
        Cell('temporary', 'A+ B+ R+ A:abcd R2 B:12 R2 A:e');
        Cell('temporary', 'A+ A:abcd B+ R+ R2 B:12 R2 A:e');
        Cell('temporary', 'A+ A:abcd B+ B:12 R+ R2 A:efgh R2 R2');
        Cell('temporary', 'A+ A:abcdef R+ R2 B+ B:12 R2 A:g R2');
        Cell('temporary', 'A+ A:abcd B+ length B:123456 length A:e length');
        Checks.Expect('A+ B+ R+ A:abcd R2 B:12 R2 A:e', '[ab] [cd] 5:12cde');
        Checks.Expect('A+ A:abcd B+ R+ R2 B:12 R2 A:e', '[ab] [cd] 5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 R+ R2 A:efgh R2 R2', '[12] [cd] [ef] 8:12cdefgh');
        Checks.Expect('A+ A:abcdef R+ R2 B+ B:12 R2 A:g R2', '[ab] [cd] [ef] 7:12cdefg');
        Checks.Expect('A+ A:abcd B+ length B:123456 length A:e length', '[4] [6] [6] 6:1234e6');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_ReaderBetween()
    // CLAIM: an InStream of codeunit "Temp Blob" that reads between the writes of two OutStreams, and its Length.
    begin
        Initialize();
        Cell('tempblob', 'A+ B+ R+ A:abcd R2 B:12 R2 A:e');
        Cell('tempblob', 'A+ A:abcd B+ R+ R2 B:12 R2 A:e');
        Cell('tempblob', 'A+ A:abcd B+ B:12 R+ R2 A:efgh R2 R2');
        Cell('tempblob', 'A+ A:abcdef R+ R2 B+ B:12 R2 A:g R2');
        Cell('tempblob', 'A+ A:abcd B+ length B:123456 length A:e length');
        Checks.Expect('A+ B+ R+ A:abcd R2 B:12 R2 A:e', '[ab] [cd] 5:12cde');
        Checks.Expect('A+ A:abcd B+ R+ R2 B:12 R2 A:e', '[ab] [cd] 5:12cde');
        Checks.Expect('A+ A:abcd B+ B:12 R+ R2 A:efgh R2 R2', '[12] [cd] [ef] 8:12cdefgh');
        Checks.Expect('A+ A:abcdef R+ R2 B+ B:12 R2 A:g R2', '[ab] [cd] [ef] 7:12cdefg');
        Checks.Expect('A+ A:abcd B+ length B:123456 length A:e length', '[4] [6] [6] 6:1234e6');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_ClearOfAnAssignedVariable_Raises()
    // CLAIM: Clear of an OutStream variable also takes the stream from a variable it was assigned to, or that was assigned to it; a second CreateOutStream into one of them does not.
    begin
        Initialize();
        CellThatRaises('row', 'A+ A:ab B=A A- B:z');
        CellThatRaises('row', 'A+ A:ab B=A B- A:z');
        CellThatRaises('temporary', 'A+ A:ab B=A A- B:z');
        CellThatRaises('tempblob', 'A+ A:ab B=A A- B:z');
        Cell('row', 'A+ A:ab B=A A+ B:z A:1');
        Cell('row', 'A+ A:ab B=A A- A+ A:1');
        Checks.Expect('row A+ A:ab B=A A- B:z|text', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Checks.Expect('row A+ A:ab B=A A- B:z|code', 'NotInitialized');
        Checks.Expect('row A+ A:ab B=A B- A:z|text', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Checks.Expect('row A+ A:ab B=A B- A:z|code', 'NotInitialized');
        Checks.Expect('temporary A+ A:ab B=A A- B:z|text', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Checks.Expect('temporary A+ A:ab B=A A- B:z|code', 'NotInitialized');
        Checks.Expect('tempblob A+ A:ab B=A A- B:z|text', 'Microsoft.Dynamics.Nav.Runtime.NavOutStream variable not initialized.');
        Checks.Expect('tempblob A+ A:ab B=A A- B:z|code', 'NotInitialized');
        Checks.Expect('A+ A:ab B=A A+ B:z A:1', '3:1bz');
        Checks.Expect('A+ A:ab B=A A- A+ A:1', '2:1b');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_Row_ClearOfTheBlob_KeepsPositionAndBytes()
    // CLAIM: Clear of a Blob field of a table row: the OutStreams created before write on where they stood, and the bytes before that place come back.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd clear A:e');
        Cell('row', 'A+ A:abcdef A+ A:12 clear A:3');
        Cell('row', 'A+ A:abcdefgh clear length A:z length');
        Cell('row', 'A+ A:abcdefgh clear A!emptytext');
        Cell('row', 'A+ A:abcdefgh clear A!copyempty');
        Cell('row', 'A+ A:abcdefgh clear A!json A:z');
        Cell('row', 'A+ A:abcdefgh clear A!line B+ B:1');
        Cell('row', 'A+ A:abcdefgh clear modify A:z');
        Cell('row', 'A+ A:abcdefgh clear copyrow self A:z');
        Cell('row', 'A+ A:abcdefgh clear assign A:z');
        Cell('row', 'A+ A:abcdefgh assign clear A:z');
        Cell('row', 'A+ A:abcdefgh assign assign A:z');
        Cell('row', 'A+ A:abcdef B+ B!copy clear A:g');
        Cell('row', 'A+ A:abcdef B+ clear B!copy A:g');
        Checks.Expect('A+ A:abcd clear A:e', '5:abcde');
        Checks.Expect('A+ A:abcdef A+ A:12 clear A:3', '3:123');
        Checks.Expect('A+ A:abcdefgh clear length A:z length', '[0] [9] 9:abcdefghz');
        Checks.Expect('A+ A:abcdefgh clear A!emptytext', '8:abcdefgh');
        Checks.Expect('A+ A:abcdefgh clear A!copyempty', '8:abcdefgh');
        Checks.Expect('A+ A:abcdefgh clear A!json A:z', '15:abcdefghz"p":1}');
        Checks.Expect('A+ A:abcdefgh clear A!line B+ B:1', '10:1bcdefgh<0D><0A>');
        Checks.Expect('A+ A:abcdefgh clear modify A:z', '9:abcdefghz');
        Checks.Expect('A+ A:abcdefgh clear copyrow self A:z', '9:abcdefghz');
        Checks.Expect('A+ A:abcdefgh clear assign A:z', '9:otherfghz');
        Checks.Expect('A+ A:abcdefgh assign clear A:z', '9:otherfghz');
        Checks.Expect('A+ A:abcdefgh assign assign A:z', '9:otherfghz');
        Checks.Expect('A+ A:abcdef B+ B!copy clear A:g', '7:pqrsefg');
        Checks.Expect('A+ A:abcdef B+ clear B!copy A:g', '7:pqrsefg');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_TwoStepsBetween()
    // CLAIM: two steps on the record between the writes of two OutStreams on a Blob field of a table row.
    begin
        Initialize();
        Cell('row', 'A+ B+ A:abcd modify clear A:e B:1');
        Cell('row', 'A+ B+ A:abcd modify assign A:e B:1');
        Cell('row', 'A+ B+ A:abcd modify copyrow A:e B:1');
        Cell('row', 'A+ B+ A:abcd modify self A:e B:1');
        Cell('row', 'A+ B+ A:abcd assign modify A:e B:1');
        Cell('row', 'A+ B+ A:abcd assign copyrow A:e B:1');
        Cell('row', 'A+ B+ A:abcd assign self A:e B:1');
        Cell('row', 'A+ B+ A:abcd copyrow modify A:e B:1');
        Cell('row', 'A+ B+ A:abcd copyrow assign A:e B:1');
        Cell('row', 'A+ B+ A:abcd self modify A:e B:1');
        Cell('row', 'A+ B+ A:abcd self assign A:e B:1');
        Cell('row', 'A+ B+ A:abcd self copyrow A:e B:1');
        Cell('row', 'A+ B+ A:abcd clear self A:e B:1');
        Checks.Expect('A+ B+ A:abcd modify clear A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd modify assign A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd modify copyrow A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd modify self A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd assign modify A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd assign copyrow A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd assign self A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd copyrow modify A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd copyrow assign A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd self modify A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd self assign A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd self copyrow A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd clear self A:e B:1', '5:1bcde');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_Row_CalcFields_StreamCreatedBefore()
    // CLAIM: CalcFields of a Blob field of a table row after an OutStream was created on it and wrote, and then a write through that stream.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd calc A:e');
        Cell('row', 'A+ A:a calc A:b');
        Cell('row', 'A+ B+ A:abcd calc A:e B:1');
        Cell('row', 'A+ A:abcdef A+ A:12 calc A:3');
        Cell('row', 'A+ A:abcd modify calc A:e');
        Cell('row', 'A+ B+ A:abcd modify calc A:e B:1');
        Cell('row', 'A+ B+ A:abcd modify calc calc A:e B:1');
        Cell('row', 'A+ B+ A:abcd calc clear A:e B:1');
        Cell('row', 'A+ B+ A:abcd calc modify A:e B:1');
        Cell('row', 'A+ B+ A:abcd calc assign A:e B:1');
        Cell('row', 'A+ B+ A:abcd clear calc A:e B:1');
        Cell('row', 'A+ A:abcd modify A:e calc A:f');
        Cell('row', 'A+ A:abcd modify get B+ C+ B:12 C:3 B:4');
        Cell('row', 'A+ A:abcd calc A!copy A:z');
        Cell('row', 'A+ A:abcdef B+ calc B!copy A:z');
        Cell('row', 'A+ A:abcdef A+ calc A!copy A:z');
        Cell('row', 'A+ A:abcdef modify A+ calc A!copy A:z');
        Checks.Expect('A+ A:abcd calc A:e', '5:abcde');
        Checks.Expect('A+ A:a calc A:b', '2:ab');
        Checks.Expect('A+ B+ A:abcd calc A:e B:1', '5:1bcde');
        Checks.Expect('A+ A:abcdef A+ A:12 calc A:3', '6:123def');
        Checks.Expect('A+ A:abcd modify calc A:e', '5:abcde');
        Checks.Expect('A+ B+ A:abcd modify calc A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd modify calc calc A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd calc clear A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd calc modify A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd calc assign A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd clear calc A:e B:1', '5:1bcde');
        Checks.Expect('A+ A:abcd modify A:e calc A:f', '6:abcdef');
        Checks.Expect('A+ A:abcd modify get B+ C+ B:12 C:3 B:4', '3:324');
        Checks.Expect('A+ A:abcd calc A!copy A:z', '9:abcdpqrsz');
        Checks.Expect('A+ A:abcdef B+ calc B!copy A:z', '7:pqrsefz');
        Checks.Expect('A+ A:abcdef A+ calc A!copy A:z', '5:pqrsz');
        Checks.Expect('A+ A:abcdef modify A+ calc A!copy A:z', '5:pqrsz');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_ModifyThenAWriteThenCalcFields()
    // CLAIM: CalcFields of a Blob field of a table row after a Modify and a write that nothing stored: the stored content comes back, and the OutStreams stay where they stood.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd modify B+ B:12 calc A:f B:3');
        Checks.Expect('A+ A:abcd modify B+ B:12 calc A:f B:3', '5:ab3df');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_TemporaryRow_ClearOfTheBlob_KeepsPositionAndBytes()
    // CLAIM: Clear of a Blob field of a temporary record: the OutStreams created before write on where they stood, and the bytes before that place come back.
    begin
        Initialize();
        Cell('temporary', 'A+ A:abcd clear A:e');
        Cell('temporary', 'A+ A:abcdef A+ A:12 clear A:3');
        Cell('temporary', 'A+ A:abcdefgh clear length A:z length');
        Cell('temporary', 'A+ A:abcdefgh clear A!emptytext');
        Cell('temporary', 'A+ A:abcdefgh clear A!copyempty');
        Cell('temporary', 'A+ A:abcdefgh clear A!json A:z');
        Cell('temporary', 'A+ A:abcdefgh clear A!line B+ B:1');
        Cell('temporary', 'A+ A:abcdefgh clear modify A:z');
        Cell('temporary', 'A+ A:abcdefgh clear copyrow self A:z');
        Cell('temporary', 'A+ A:abcdefgh clear assign A:z');
        Cell('temporary', 'A+ A:abcdefgh assign clear A:z');
        Cell('temporary', 'A+ A:abcdefgh assign assign A:z');
        Cell('temporary', 'A+ A:abcdef B+ B!copy clear A:g');
        Cell('temporary', 'A+ A:abcdef B+ clear B!copy A:g');
        Checks.Expect('A+ A:abcd clear A:e', '5:abcde');
        Checks.Expect('A+ A:abcdef A+ A:12 clear A:3', '3:123');
        Checks.Expect('A+ A:abcdefgh clear length A:z length', '[0] [9] 9:abcdefghz');
        Checks.Expect('A+ A:abcdefgh clear A!emptytext', '8:abcdefgh');
        Checks.Expect('A+ A:abcdefgh clear A!copyempty', '8:abcdefgh');
        Checks.Expect('A+ A:abcdefgh clear A!json A:z', '15:abcdefghz"p":1}');
        Checks.Expect('A+ A:abcdefgh clear A!line B+ B:1', '10:1bcdefgh<0D><0A>');
        Checks.Expect('A+ A:abcdefgh clear modify A:z', '9:abcdefghz');
        Checks.Expect('A+ A:abcdefgh clear copyrow self A:z', '9:abcdefghz');
        Checks.Expect('A+ A:abcdefgh clear assign A:z', '9:otherfghz');
        Checks.Expect('A+ A:abcdefgh assign clear A:z', '9:otherfghz');
        Checks.Expect('A+ A:abcdefgh assign assign A:z', '9:otherfghz');
        Checks.Expect('A+ A:abcdef B+ B!copy clear A:g', '7:pqrsefg');
        Checks.Expect('A+ A:abcdef B+ clear B!copy A:g', '7:pqrsefg');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_TwoStepsBetween()
    // CLAIM: two steps on the record between the writes of two OutStreams on a Blob field of a temporary record.
    begin
        Initialize();
        Cell('temporary', 'A+ B+ A:abcd modify clear A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd modify assign A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd modify copyrow A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd modify self A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd assign modify A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd assign copyrow A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd assign self A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd copyrow modify A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd copyrow assign A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd self modify A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd self assign A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd self copyrow A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd clear self A:e B:1');
        Checks.Expect('A+ B+ A:abcd modify clear A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd modify assign A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd modify copyrow A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd modify self A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd assign modify A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd assign copyrow A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd assign self A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd copyrow modify A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd copyrow assign A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd self modify A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd self assign A:e B:1', '5:1thee');
        Checks.Expect('A+ B+ A:abcd self copyrow A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd clear self A:e B:1', '5:1bcde');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_TemporaryRow_CalcFields_StreamCreatedBefore()
    // CLAIM: CalcFields of a Blob field of a temporary record after an OutStream was created on it and wrote, and then a write through that stream.
    begin
        Initialize();
        Cell('temporary', 'A+ A:abcd calc A:e');
        Cell('temporary', 'A+ A:a calc A:b');
        Cell('temporary', 'A+ B+ A:abcd calc A:e B:1');
        Cell('temporary', 'A+ A:abcdef A+ A:12 calc A:3');
        Cell('temporary', 'A+ A:abcd modify calc A:e');
        Cell('temporary', 'A+ B+ A:abcd modify calc A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd modify calc calc A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd calc clear A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd calc modify A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd calc assign A:e B:1');
        Cell('temporary', 'A+ B+ A:abcd clear calc A:e B:1');
        Cell('temporary', 'A+ A:abcd modify A:e calc A:f');
        Cell('temporary', 'A+ A:abcd modify get B+ C+ B:12 C:3 B:4');
        Cell('temporary', 'A+ A:abcd calc A!copy A:z');
        Cell('temporary', 'A+ A:abcdef B+ calc B!copy A:z');
        Cell('temporary', 'A+ A:abcdef A+ calc A!copy A:z');
        Cell('temporary', 'A+ A:abcdef modify A+ calc A!copy A:z');
        Checks.Expect('A+ A:abcd calc A:e', '4:abcd');
        Checks.Expect('A+ A:a calc A:b', '1:a');
        Checks.Expect('A+ B+ A:abcd calc A:e B:1', '4:abcd');
        Checks.Expect('A+ A:abcdef A+ A:12 calc A:3', '6:12cdef');
        Checks.Expect('A+ A:abcd modify calc A:e', '5:abcde');
        Checks.Expect('A+ B+ A:abcd modify calc A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd modify calc calc A:e B:1', '5:1bcde');
        Checks.Expect('A+ B+ A:abcd calc clear A:e B:1', '0:');
        Checks.Expect('A+ B+ A:abcd calc modify A:e B:1', '4:abcd');
        Checks.Expect('A+ B+ A:abcd calc assign A:e B:1', '5:other');
        Checks.Expect('A+ B+ A:abcd clear calc A:e B:1', '0:');
        Checks.Expect('A+ A:abcd modify A:e calc A:f', '6:abcdef');
        Checks.Expect('A+ A:abcd modify get B+ C+ B:12 C:3 B:4', '3:324');
        Checks.Expect('A+ A:abcd calc A!copy A:z', '4:abcd');
        Checks.Expect('A+ A:abcdef B+ calc B!copy A:z', '6:abcdef');
        Checks.Expect('A+ A:abcdef A+ calc A!copy A:z', '6:abcdef');
        Checks.Expect('A+ A:abcdef modify A+ calc A!copy A:z', '5:pqrsz');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_ModifyThenAWriteThenCalcFields()
    // CLAIM: CalcFields of a Blob field of a temporary record after a Modify and a write that nothing stored: the stored content comes back, and the OutStreams stay where they stood.
    begin
        Initialize();
        Cell('temporary', 'A+ A:abcd modify B+ B:12 calc A:f B:3');
        Checks.Expect('A+ A:abcd modify B+ B:12 calc A:f B:3', '5:ab3df');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_WholeCopyEndsTheBlob()
    // CLAIM: CopyStream of a whole InStream through any of several OutStreams on a Blob field of a table row: the Blob ends at the place that stream has then, and a write of another one beyond it brings the bytes between back.
    begin
        Initialize();
        Cell('row', 'A+ A:ab B+ B:123456 A!copy');
        Cell('row', 'A+ A:ab B+ B:123456 A!copy A:8 B:7');
        Cell('row', 'A+ A:ab B+ B:123456 A!copyempty');
        Cell('row', 'A+ A:ab B+ B:123456 A!copyempty A:8 B:7');
        Cell('row', 'A+ A:abcdef B+ B!copy A:z');
        Cell('row', 'A+ A:abcdef B+ B!copy length A!copyempty');
        Cell('row', 'A+ A:abcdef A+ A!copy B+ A:z B:1');
        Cell('row', 'A+ B+ A:abc B!copyempty');
        Cell('row', 'A+ A:abcdefgh B+ B!copy R+ A!emptytext R2 R2 R2');
        Checks.Expect('A+ A:ab B+ B:123456 A!copy', '6:12pqrs');
        Checks.Expect('A+ A:ab B+ B:123456 A!copy A:8 B:7', '7:12pqrs7');
        Checks.Expect('A+ A:ab B+ B:123456 A!copyempty', '2:12');
        Checks.Expect('A+ A:ab B+ B:123456 A!copyempty A:8 B:7', '7:1284567');
        Checks.Expect('A+ A:abcdef B+ B!copy A:z', '7:pqrsefz');
        Checks.Expect('A+ A:abcdef B+ B!copy length A!copyempty', '[4] 6:pqrsef');
        Checks.Expect('A+ A:abcdef A+ A!copy B+ A:z B:1', '5:1qrsz');
        Checks.Expect('A+ B+ A:abc B!copyempty', '0:');
        Checks.Expect('A+ A:abcdefgh B+ B!copy R+ A!emptytext R2 R2 R2', '[pq] [rs] [ef] 8:pqrsefgh');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_CopyFromTheSameBlob()
    // CLAIM: CopyStream from an InStream of the same Blob through one of several OutStreams on a Blob field of a table row: it reads from the place of the OutStream.
    begin
        Initialize();
        Cell('row', 'A+ A:abcd R+ B+ B!self');
        Cell('row', 'A+ A:abcd R+ B+ B!self A:z B:1');
        Cell('row', 'A+ A:abcd B+ R+ B:1 B!self A:z');
        Cell('row', 'A+ A:abcd B+ R+ B:12 A!self B:3 A:z');
        Cell('row', 'A+ B+ A:abcd B:1 R+ A!self');
        Cell('row', 'A+ A:abcd R+ R2 B+ B!self A:z');
        Cell('row', 'A+ A:abcd B+ B:1 R+ R2 A!self A:z B:9');
        Cell('row', 'A+ A:abcd B+ B:1 R+ B!self3 A:z B:9');
        Checks.Expect('A+ A:abcd R+ B+ B!self', '8:abcdabcd');
        Checks.Expect('A+ A:abcd R+ B+ B!self A:z B:1', '9:abcdzbcd1');
        Checks.Expect('A+ A:abcd B+ R+ B:1 B!self A:z', '7:1bcdzcd');
        Checks.Expect('A+ A:abcd B+ R+ B:12 A!self B:3 A:z', '5:123dz');
        Checks.Expect('A+ B+ A:abcd B:1 R+ A!self', '4:1bcd');
        Checks.Expect('A+ A:abcd R+ R2 B+ B!self A:z', '[ab] 8:abcdzbcd');
        Checks.Expect('A+ A:abcd B+ B:1 R+ R2 A!self A:z B:9', '[1b] 5:19cdz');
        Checks.Expect('A+ A:abcd B+ B:1 R+ B!self3 A:z B:9', '8:1bcdzcd9');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_WholeCopyEndsTheBlob()
    // CLAIM: CopyStream of a whole InStream through any of several OutStreams on a Blob field of a temporary record: the Blob ends at the place that stream has then, and a write of another one beyond it brings the bytes between back.
    begin
        Initialize();
        Cell('temporary', 'A+ A:ab B+ B:123456 A!copy');
        Cell('temporary', 'A+ A:ab B+ B:123456 A!copy A:8 B:7');
        Cell('temporary', 'A+ A:ab B+ B:123456 A!copyempty');
        Cell('temporary', 'A+ A:ab B+ B:123456 A!copyempty A:8 B:7');
        Cell('temporary', 'A+ A:abcdef B+ B!copy A:z');
        Cell('temporary', 'A+ A:abcdef B+ B!copy length A!copyempty');
        Cell('temporary', 'A+ A:abcdef A+ A!copy B+ A:z B:1');
        Cell('temporary', 'A+ B+ A:abc B!copyempty');
        Cell('temporary', 'A+ A:abcdefgh B+ B!copy R+ A!emptytext R2 R2 R2');
        Checks.Expect('A+ A:ab B+ B:123456 A!copy', '6:12pqrs');
        Checks.Expect('A+ A:ab B+ B:123456 A!copy A:8 B:7', '7:12pqrs7');
        Checks.Expect('A+ A:ab B+ B:123456 A!copyempty', '2:12');
        Checks.Expect('A+ A:ab B+ B:123456 A!copyempty A:8 B:7', '7:1284567');
        Checks.Expect('A+ A:abcdef B+ B!copy A:z', '7:pqrsefz');
        Checks.Expect('A+ A:abcdef B+ B!copy length A!copyempty', '[4] 6:pqrsef');
        Checks.Expect('A+ A:abcdef A+ A!copy B+ A:z B:1', '5:1qrsz');
        Checks.Expect('A+ B+ A:abc B!copyempty', '0:');
        Checks.Expect('A+ A:abcdefgh B+ B!copy R+ A!emptytext R2 R2 R2', '[pq] [rs] [ef] 8:pqrsefgh');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TemporaryRow_CopyFromTheSameBlob()
    // CLAIM: CopyStream from an InStream of the same Blob through one of several OutStreams on a Blob field of a temporary record: it reads from the place of the OutStream.
    begin
        Initialize();
        Cell('temporary', 'A+ A:abcd R+ B+ B!self');
        Cell('temporary', 'A+ A:abcd R+ B+ B!self A:z B:1');
        Cell('temporary', 'A+ A:abcd B+ R+ B:1 B!self A:z');
        Cell('temporary', 'A+ A:abcd B+ R+ B:12 A!self B:3 A:z');
        Cell('temporary', 'A+ B+ A:abcd B:1 R+ A!self');
        Cell('temporary', 'A+ A:abcd R+ R2 B+ B!self A:z');
        Cell('temporary', 'A+ A:abcd B+ B:1 R+ R2 A!self A:z B:9');
        Cell('temporary', 'A+ A:abcd B+ B:1 R+ B!self3 A:z B:9');
        Checks.Expect('A+ A:abcd R+ B+ B!self', '8:abcdabcd');
        Checks.Expect('A+ A:abcd R+ B+ B!self A:z B:1', '9:abcdzbcd1');
        Checks.Expect('A+ A:abcd B+ R+ B:1 B!self A:z', '7:1bcdzcd');
        Checks.Expect('A+ A:abcd B+ R+ B:12 A!self B:3 A:z', '5:123dz');
        Checks.Expect('A+ B+ A:abcd B:1 R+ A!self', '4:1bcd');
        Checks.Expect('A+ A:abcd R+ R2 B+ B!self A:z', '[ab] 8:abcdzbcd');
        Checks.Expect('A+ A:abcd B+ B:1 R+ R2 A!self A:z B:9', '[1b] 5:19cdz');
        Checks.Expect('A+ A:abcd B+ B:1 R+ B!self3 A:z B:9', '8:1bcdzcd9');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_WholeCopyEndsTheBlob()
    // CLAIM: CopyStream of a whole InStream through any of several OutStreams on codeunit "Temp Blob": the Blob ends at the place that stream has then, and a write of another one beyond it brings the bytes between back.
    begin
        Initialize();
        Cell('tempblob', 'A+ A:ab B+ B:123456 A!copy');
        Cell('tempblob', 'A+ A:ab B+ B:123456 A!copy A:8 B:7');
        Cell('tempblob', 'A+ A:ab B+ B:123456 A!copyempty');
        Cell('tempblob', 'A+ A:ab B+ B:123456 A!copyempty A:8 B:7');
        Cell('tempblob', 'A+ A:abcdef B+ B!copy A:z');
        Cell('tempblob', 'A+ A:abcdef B+ B!copy length A!copyempty');
        Cell('tempblob', 'A+ A:abcdef A+ A!copy B+ A:z B:1');
        Cell('tempblob', 'A+ B+ A:abc B!copyempty');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!copy R+ A!emptytext R2 R2 R2');
        Checks.Expect('A+ A:ab B+ B:123456 A!copy', '6:12pqrs');
        Checks.Expect('A+ A:ab B+ B:123456 A!copy A:8 B:7', '7:12pqrs7');
        Checks.Expect('A+ A:ab B+ B:123456 A!copyempty', '2:12');
        Checks.Expect('A+ A:ab B+ B:123456 A!copyempty A:8 B:7', '7:1284567');
        Checks.Expect('A+ A:abcdef B+ B!copy A:z', '7:pqrsefz');
        Checks.Expect('A+ A:abcdef B+ B!copy length A!copyempty', '[4] 6:pqrsef');
        Checks.Expect('A+ A:abcdef A+ A!copy B+ A:z B:1', '5:1qrsz');
        Checks.Expect('A+ B+ A:abc B!copyempty', '0:');
        Checks.Expect('A+ A:abcdefgh B+ B!copy R+ A!emptytext R2 R2 R2', '[pq] [rs] [ef] 8:pqrsefgh');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_CopyFromTheSameBlob()
    // CLAIM: CopyStream from an InStream of the same Blob through one of several OutStreams on codeunit "Temp Blob": it reads from the place of the OutStream.
    begin
        Initialize();
        Cell('tempblob', 'A+ A:abcd R+ B+ B!self');
        Cell('tempblob', 'A+ A:abcd R+ B+ B!self A:z B:1');
        Cell('tempblob', 'A+ A:abcd B+ R+ B:1 B!self A:z');
        Cell('tempblob', 'A+ A:abcd B+ R+ B:12 A!self B:3 A:z');
        Cell('tempblob', 'A+ B+ A:abcd B:1 R+ A!self');
        Cell('tempblob', 'A+ A:abcd R+ R2 B+ B!self A:z');
        Cell('tempblob', 'A+ A:abcd B+ B:1 R+ R2 A!self A:z B:9');
        Cell('tempblob', 'A+ A:abcd B+ B:1 R+ B!self3 A:z B:9');
        Checks.Expect('A+ A:abcd R+ B+ B!self', '8:abcdabcd');
        Checks.Expect('A+ A:abcd R+ B+ B!self A:z B:1', '9:abcdzbcd1');
        Checks.Expect('A+ A:abcd B+ R+ B:1 B!self A:z', '7:1bcdzcd');
        Checks.Expect('A+ A:abcd B+ R+ B:12 A!self B:3 A:z', '5:123dz');
        Checks.Expect('A+ B+ A:abcd B:1 R+ A!self', '4:1bcd');
        Checks.Expect('A+ A:abcd R+ R2 B+ B!self A:z', '[ab] 8:abcdzbcd');
        Checks.Expect('A+ A:abcd B+ B:1 R+ R2 A!self A:z B:9', '[1b] 5:19cdz');
        Checks.Expect('A+ A:abcd B+ B:1 R+ B!self3 A:z B:9', '8:1bcdzcd9');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_MoreWriters()
    // CLAIM: other values of Write and WriteTo of a JSON and an XML node on two OutStreams of a Blob field of a table row.
    begin
        Initialize();
        Cell('row', 'A+ A:abcdefgh B+ B!boolean A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!boolean B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!biginteger A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!biginteger B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!byte A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!byte B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!option A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!option B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!jsonarray A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!jsonarray B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!jsonvalue A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!jsonvalue B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!jsontoken A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!jsontoken B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!xmlelement A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!xmlelement B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!xmlnode A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!xmlnode B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!xmlcomment A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!xmlcomment B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!xmltext A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!xmltext B:5 A:z');
        Cell('row', 'A+ A:abcdefgh B+ B!xmlattr A:z B:3');
        Cell('row', 'A+ A:ab B+ B:1234 A!xmlattr B:5 A:z');
        Checks.Expect('A+ A:abcdefgh B+ B!boolean A:z B:3', '9:<01><00><00><00>3fghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!boolean B:5 A:z', '7:12<01><00>5<00>z');
        Checks.Expect('A+ A:abcdefgh B+ B!biginteger A:z B:3', '9:222222223');
        Checks.Expect('A+ A:ab B+ B:1234 A!biginteger B:5 A:z', '11:1222522222z');
        Checks.Expect('A+ A:abcdefgh B+ B!byte A:z B:3', '9:23cdefghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!byte B:5 A:z', '5:122z5');
        Checks.Expect('A+ A:abcdefgh B+ B!option A:z B:3', '9:<02><00><00><00>3fghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!option B:5 A:z', '7:12<02><00>5<00>z');
        Checks.Expect('A+ A:abcdefgh B+ B!jsonarray A:z B:3', '9:31]defghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!jsonarray B:5 A:z', '5:12z15');
        Checks.Expect('A+ A:abcdefgh B+ B!jsonvalue A:z B:3', '9:3q"defghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!jsonvalue B:5 A:z', '5:12zq5');
        Checks.Expect('A+ A:abcdefgh B+ B!jsontoken A:z B:3', '9:3"p":1}hz');
        Checks.Expect('A+ A:ab B+ B:1234 A!jsontoken B:5 A:z', '9:12z"5":1}');
        Checks.Expect('A+ A:abcdefgh B+ B!xmlelement A:z B:3', '9:3<BB><BF><q<20>/>z');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmlelement B:5 A:z', '7:12zq5/>');
        Checks.Expect('A+ A:abcdefgh B+ B!xmlnode A:z B:3', '9:3<BB><BF><q<20>/>z');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmlnode B:5 A:z', '7:12zq5/>');
        Checks.Expect('A+ A:abcdefgh B+ B!xmlcomment A:z B:3', '11:3<BB><BF><!--qz->');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmlcomment B:5 A:z', '10:12z!5-q-->');
        Checks.Expect('A+ A:abcdefgh B+ B!xmltext A:z B:3', '9:3<BB><BF>qefghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmltext B:5 A:z', '5:12z45');
        Checks.Expect('A+ A:abcdefgh B+ B!xmlattr A:z B:3', '9:q="r"3ghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmlattr B:5 A:z', '8:12q=5r"z');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_Row_ExportsStart()
    // CLAIM: Query.SaveAsXml, XmlPort.Export and Report.SaveAs on one of two OutStreams of a Blob field of a table row: the first bytes of the Blob.
    begin
        Initialize();
        Cell('row', 'A+ A:abcdefgh B+ B!queryxml A:z B:3 start');
        Cell('row', 'A+ A:ab B+ B:1234 A!queryxml B:5 A:z start');
        Cell('row', 'A+ A:abcdefgh B+ B!portxml A:z B:3 start');
        Cell('row', 'A+ A:ab B+ B:1234 A!portxml B:5 A:z start');
        Cell('row', 'A+ A:abcdefgh B+ B!reportxml A:z B:3 start');
        Cell('row', 'A+ A:ab B+ B:1234 A!reportxml B:5 A:z start');
        Cell('row', 'A+ A:abcd clear A!queryxml A:z start');
        Cell('row', 'A+ A:abcd clear A!portxml A:z start');
        Checks.Expect('A+ A:abcdefgh B+ B!queryxml A:z B:3 start', '3<BB><BF><?xmlzversion="');
        Checks.Expect('A+ A:ab B+ B:1234 A!queryxml B:5 A:z start', '12z?5ml<20>version="1.0"');
        Checks.Expect('A+ A:abcdefgh B+ B!portxml A:z B:3 start', '<?xml<20>vezsion="1.0"<2');
        Checks.Expect('A+ A:ab B+ B:1234 A!portxml B:5 A:z start', '12<?5ml<20>version="1.0"');
        Checks.Expect('A+ A:abcdefgh B+ B!reportxml A:z B:3 start', '3<BB><BF><?xmlzversion="');
        Checks.Expect('A+ A:ab B+ B:1234 A!reportxml B:5 A:z start', '12z<BB>5<?xml<20>version');
        Checks.Expect('A+ A:abcd clear A!queryxml A:z start', 'abcdz?xml<20>version="1.');
        Checks.Expect('A+ A:abcd clear A!portxml A:z start', 'abcd<?xml<20>version="1.');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_MoreWriters()
    // CLAIM: other values of Write and WriteTo of a JSON and an XML node on two OutStreams of codeunit "Temp Blob".
    begin
        Initialize();
        Cell('tempblob', 'A+ A:abcdefgh B+ B!boolean A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!boolean B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!biginteger A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!biginteger B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!byte A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!byte B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!option A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!option B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!jsonarray A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!jsonarray B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!jsonvalue A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!jsonvalue B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!jsontoken A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!jsontoken B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!xmlelement A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!xmlelement B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!xmlnode A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!xmlnode B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!xmlcomment A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!xmlcomment B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!xmltext A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!xmltext B:5 A:z');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!xmlattr A:z B:3');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!xmlattr B:5 A:z');
        Checks.Expect('A+ A:abcdefgh B+ B!boolean A:z B:3', '9:<01><00><00><00>3fghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!boolean B:5 A:z', '7:12<01><00>5<00>z');
        Checks.Expect('A+ A:abcdefgh B+ B!biginteger A:z B:3', '9:222222223');
        Checks.Expect('A+ A:ab B+ B:1234 A!biginteger B:5 A:z', '11:1222522222z');
        Checks.Expect('A+ A:abcdefgh B+ B!byte A:z B:3', '9:23cdefghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!byte B:5 A:z', '5:122z5');
        Checks.Expect('A+ A:abcdefgh B+ B!option A:z B:3', '9:<02><00><00><00>3fghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!option B:5 A:z', '7:12<02><00>5<00>z');
        Checks.Expect('A+ A:abcdefgh B+ B!jsonarray A:z B:3', '9:31]defghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!jsonarray B:5 A:z', '5:12z15');
        Checks.Expect('A+ A:abcdefgh B+ B!jsonvalue A:z B:3', '9:3q"defghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!jsonvalue B:5 A:z', '5:12zq5');
        Checks.Expect('A+ A:abcdefgh B+ B!jsontoken A:z B:3', '9:3"p":1}hz');
        Checks.Expect('A+ A:ab B+ B:1234 A!jsontoken B:5 A:z', '9:12z"5":1}');
        Checks.Expect('A+ A:abcdefgh B+ B!xmlelement A:z B:3', '9:3<BB><BF><q<20>/>z');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmlelement B:5 A:z', '7:12zq5/>');
        Checks.Expect('A+ A:abcdefgh B+ B!xmlnode A:z B:3', '9:3<BB><BF><q<20>/>z');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmlnode B:5 A:z', '7:12zq5/>');
        Checks.Expect('A+ A:abcdefgh B+ B!xmlcomment A:z B:3', '11:3<BB><BF><!--qz->');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmlcomment B:5 A:z', '10:12z!5-q-->');
        Checks.Expect('A+ A:abcdefgh B+ B!xmltext A:z B:3', '9:3<BB><BF>qefghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmltext B:5 A:z', '5:12z45');
        Checks.Expect('A+ A:abcdefgh B+ B!xmlattr A:z B:3', '9:q="r"3ghz');
        Checks.Expect('A+ A:ab B+ B:1234 A!xmlattr B:5 A:z', '8:12q=5r"z');
        Checks.Verify();
    end;

    [Test]
    procedure TwoOutStreams_TempBlob_ExportsStart()
    // CLAIM: Query.SaveAsXml, XmlPort.Export and Report.SaveAs on one of two OutStreams of codeunit "Temp Blob": the first bytes of the Blob.
    begin
        Initialize();
        Cell('tempblob', 'A+ A:abcdefgh B+ B!queryxml A:z B:3 start');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!queryxml B:5 A:z start');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!portxml A:z B:3 start');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!portxml B:5 A:z start');
        Cell('tempblob', 'A+ A:abcdefgh B+ B!reportxml A:z B:3 start');
        Cell('tempblob', 'A+ A:ab B+ B:1234 A!reportxml B:5 A:z start');
        Checks.Expect('A+ A:abcdefgh B+ B!queryxml A:z B:3 start', '3<BB><BF><?xmlzversion="');
        Checks.Expect('A+ A:ab B+ B:1234 A!queryxml B:5 A:z start', '12z?5ml<20>version="1.0"');
        Checks.Expect('A+ A:abcdefgh B+ B!portxml A:z B:3 start', '<?xml<20>vezsion="1.0"<2');
        Checks.Expect('A+ A:ab B+ B:1234 A!portxml B:5 A:z start', '12<?5ml<20>version="1.0"');
        Checks.Expect('A+ A:abcdefgh B+ B!reportxml A:z B:3 start', '3<BB><BF><?xmlzversion="');
        Checks.Expect('A+ A:ab B+ B:1234 A!reportxml B:5 A:z start', '12z<BB>5<?xml<20>version');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_Row_JsonBehindText_StaysThere()
    // CLAIM: WriteTo of a JSON object, array and value on an OutStream that wrote a text: it writes behind the text and the stream stays in front of it.
    begin
        Initialize();
        Cell('row', 'A+ A:ab A!json A:z');
        Cell('row', 'A+ A:ab A!jsonarray A:z');
        Cell('row', 'A+ A:ab A!jsonvalue A:z');
        Cell('row', 'A+ A:ab A!json A!jsonarray A:z');
        Checks.Expect('A+ A:ab A!json A:z', '9:abz"p":1}');
        Checks.Expect('A+ A:ab A!jsonarray A:z', '5:abz1]');
        Checks.Expect('A+ A:ab A!jsonvalue A:z', '5:abzq"');
        Checks.Expect('A+ A:ab A!json A!jsonarray A:z', '9:abz1]":1}');
        Checks.Verify();
    end;

    // Plays the steps of a script, separated by spaces, on one Blob and answers '<number of bytes>:<content>'. A byte outside 33..126 reads <hex>.
    //   A+       CreateOutStream into the variable A (also B and C); A+u, A+w, A+x, A+d: with TextEncoding UTF8, UTF16, Windows, MSDos
    //   A:text   A.WriteText(text)          A!name   another writer, see WriteWith       A=B   the variable A is assigned the variable B
    //   A(text   written by a procedure that gets A as a var parameter; A)text: by value
    //   A!self   CopyStream from the InStream (A!self3: three bytes)    start, at the end: only the first 24 characters of the content
    //   A-       Clear(A)                   any other step: see Between
    local procedure Play(Host: Text; Script: Text) Result: Text
    var
        Row: Record "LT P89 Rec";
        TempRow: Record "LT P89 Rec" temporary;
        TempBlob: Codeunit "Temp Blob";
        Outs: array[3] of OutStream;
        InS: InStream;
        Step: Text;
        Value: Text;
        I: Integer;
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        TempRow.Id := 1;
        TempRow.Insert();
        foreach Step in Script.Split(' ') do begin
            I := StrPos('ABC', CopyStr(Step, 1, 1));
            if I = 0 then
                Between(Host, Step, Row, TempRow, TempBlob, InS, Result)
            else
                case CopyStr(Step, 2, 1) of
                    '+':
                        Open(Host, CopyStr(Step, 3), Row, TempRow, TempBlob, Outs[I]);
                    ':':
                        Outs[I].WriteText(CopyStr(Step, 3));
                    '!':
                        case CopyStr(Step, 3) of
                            'self':
                                CopyStream(Outs[I], InS);
                            'self3':
                                CopyStream(Outs[I], InS, 3);
                            else
                                WriteWith(Outs[I], CopyStr(Step, 3));
                        end;
                    '=':
                        Outs[I] := Outs[StrPos('ABC', CopyStr(Step, 3, 1))];
                    '(':
                        WriteByVar(Outs[I], CopyStr(Step, 3));
                    ')':
                        WriteByValue(Outs[I], CopyStr(Step, 3));
                    '-':
                        Clear(Outs[I]);
                end;
        end;
        Value := Content(Host, Row, TempRow, TempBlob);
        if Script.EndsWith(' start') then
            Value := CopyStr(Value, StrPos(Value, ':') + 1, 24);
        Result += Value;
    end;

    local procedure Open(Host: Text; Encoding: Text; var Row: Record "LT P89 Rec"; var TempRow: Record "LT P89 Rec" temporary; var TempBlob: Codeunit "Temp Blob"; var Out: OutStream)
    begin
        case Host of
            'row':
                if Encoding = '' then
                    Row.Data.CreateOutStream(Out)
                else
                    Row.Data.CreateOutStream(Out, EncodingOf(Encoding));
            'temporary':
                if Encoding = '' then
                    TempRow.Data.CreateOutStream(Out)
                else
                    TempRow.Data.CreateOutStream(Out, EncodingOf(Encoding));
            'tempblob':
                if Encoding = '' then
                    TempBlob.CreateOutStream(Out)
                else
                    TempBlob.CreateOutStream(Out, EncodingOf(Encoding));
        end;
    end;

    local procedure EncodingOf(Name: Text): TextEncoding
    begin
        case Name of
            'u':
                exit(TextEncoding::UTF8);
            'w':
                exit(TextEncoding::UTF16);
            'x':
                exit(TextEncoding::Windows);
            'd':
                exit(TextEncoding::MSDos);
        end;
    end;

    local procedure WriteByVar(var Out: OutStream; Value: Text)
    begin
        Out.WriteText(Value);
    end;

    local procedure WriteByValue(Out: OutStream; Value: Text)
    begin
        Out.WriteText(Value);
    end;

    local procedure WriteWith(var Out: OutStream; Name: Text)
    var
        Source: Codeunit "Temp Blob";
        SourceOut: OutStream;
        SourceIn: InStream;
        Big: BigText;
        Json: JsonObject;
        Xml: XmlDocument;
        Ch: Char;
        N: Integer;
        Number: Integer;
        BigNumber: BigInteger;
        SmallNumber: Byte;
        Choice: Option a,b,c;
        Arr: JsonArray;
        Val: JsonValue;
        Token: JsonToken;
        Element: XmlElement;
        Node: XmlNode;
        Comment: XmlComment;
        TextNode: XmlText;
        Attribute: XmlAttribute;
    begin
        Number := 842150450;
        BigNumber := 3617008641903833650L;
        SmallNumber := 50;
        Choice := Choice::c;
        Ch := '#';
        case Name of
            'emptytext':
                Out.WriteText('');
            'line':
                Out.WriteText();
            'writetextlength':
                Out.WriteText('pqrs', 2);
            'write':
                Out.Write('pq');
            'writelength':
                Out.Write('pqrs', 2);
            'writeempty':
                Out.Write('');
            'integer':
                Out.Write(Number);
            'char':
                Out.Write(Ch);
            'bigtext':
                begin
                    Big.AddText('pqr');
                    Big.Write(Out);
                end;
            'copy', 'copylength', 'copyempty':
                begin
                    Source.CreateOutStream(SourceOut);
                    if Name <> 'copyempty' then
                        SourceOut.WriteText('pqrs');
                    Source.CreateInStream(SourceIn);
                    if Name = 'copylength' then
                        CopyStream(Out, SourceIn, 2)
                    else
                        CopyStream(Out, SourceIn);
                end;
            'json':
                begin
                    Json.Add('p', 1);
                    Json.WriteTo(Out);
                end;
            'xml':
                begin
                    XmlDocument.ReadFrom('<p/>', Xml);
                    Xml.WriteTo(Out);
                end;
            'boolean':
                Out.Write(true);
            'biginteger':
                Out.Write(BigNumber);
            'byte':
                Out.Write(SmallNumber);
            'option':
                Out.Write(Choice);
            'jsonarray':
                begin
                    Arr.Add(1);
                    Arr.WriteTo(Out);
                end;
            'jsonvalue':
                begin
                    Val.SetValue('q');
                    Val.WriteTo(Out);
                end;
            'jsontoken':
                begin
                    Json.Add('p', 1);
                    Token := Json.AsToken();
                    Token.WriteTo(Out);
                end;
            'xmlelement':
                begin
                    Element := XmlElement.Create('q');
                    Element.WriteTo(Out);
                end;
            'xmlnode':
                begin
                    Node := XmlElement.Create('q').AsXmlNode();
                    Node.WriteTo(Out);
                end;
            'xmlcomment':
                begin
                    Comment := XmlComment.Create('q');
                    Comment.WriteTo(Out);
                end;
            'xmltext':
                begin
                    TextNode := XmlText.Create('q');
                    TextNode.WriteTo(Out);
                end;
            'xmlattr':
                begin
                    Attribute := XmlAttribute.Create('q', 'r');
                    Attribute.WriteTo(Out);
                end;
            'queryxml':
                Query.SaveAsXml(Query::"ALT Universal Query", Out);
            'portxml':
                Xmlport.Export(Xmlport::"LT Y24 Row Xml", Out);
            'reportxml':
                Report.SaveAs(Report::"LT RPStr Rpt", '', ReportFormat::Xml, Out);
            'used':
                N := Out.WriteText('pq');
        end;
    end;

    local procedure Between(Host: Text; Step: Text; var Row: Record "LT P89 Rec"; var TempRow: Record "LT P89 Rec" temporary; var TempBlob: Codeunit "Temp Blob"; var InS: InStream; var Result: Text)
    var
        Other: Record "LT P89 Rec" temporary;
        Stored: Record "LT P89 Rec";
        Out: OutStream;
        Value: Text;
    begin
        if Step = 'fill' then begin
            Open(Host, '', Row, TempRow, TempBlob, Out);
            Out.WriteText('ABCDEFGH');
            exit;
        end;
        // R+ opens the InStream, R2 reads two characters with it.
        case Step of
            'R+':
                begin
                    case Host of
                        'row':
                            Row.Data.CreateInStream(InS);
                        'temporary':
                            TempRow.Data.CreateInStream(InS);
                        'tempblob':
                            TempBlob.CreateInStream(InS);
                    end;
                    exit;
                end;
            'R2':
                begin
                    InS.ReadText(Value, 2);
                    Result += '[' + Value + '] ';
                    exit;
                end;
            'length':
                begin
                    case Host of
                        'row':
                            Result += '[' + Format(Row.Data.Length()) + '] ';
                        'temporary':
                            Result += '[' + Format(TempRow.Data.Length()) + '] ';
                        'tempblob':
                            Result += '[' + Format(TempBlob.Length()) + '] ';
                    end;
                    exit;
                end;
        end;
        if Host = 'tempblob' then begin
            case Step of
                'clear':
                    Clear(TempBlob);
                'assign':
                    begin
                        Other.Data.CreateOutStream(Out);
                        Out.WriteText('other');
                        TempBlob.FromRecord(Other, Other.FieldNo(Data));
                    end;
            end;
            exit;
        end;
        if Host = 'temporary' then begin
            case Step of
                'clear':
                    Clear(TempRow.Data);
                'modify':
                    TempRow.Modify();
                'calc':
                    TempRow.CalcFields(Data);
                'get':
                    TempRow.Get(1);
                'init':
                    TempRow.Init();
                'hasvalue':
                    Result += '[' + Format(TempRow.Data.HasValue()) + '] ';
                'assign':
                    begin
                        Other.Data.CreateOutStream(Out);
                        Out.WriteText('other');
                        TempRow.Data := Other.Data;
                    end;
                'copyrow':
                    Other := TempRow;
                'self':
                    TempRow.Data := TempRow.Data;
            end;
            exit;
        end;
        case Step of
            'clear':
                Clear(Row.Data);
            'modify':
                Row.Modify();
            'calc':
                Row.CalcFields(Data);
            'get':
                Row.Get(1);
            'init':
                Row.Init();
            'hasvalue':
                Result += '[' + Format(Row.Data.HasValue()) + '] ';
            'assign':
                begin
                    Other.Data.CreateOutStream(Out);
                    Out.WriteText('other');
                    Row.Data := Other.Data;
                end;
            'copyrow':
                Other := Row;
            'self':
                Row.Data := Row.Data;
            'stored':
                begin
                    Stored.Get(1);
                    Stored.CalcFields(Data);
                    Result += '[stored ' + Content('row', Stored, TempRow, TempBlob) + '] ';
                end;
        end;
    end;

    local procedure Content(Host: Text; var Row: Record "LT P89 Rec"; var TempRow: Record "LT P89 Rec" temporary; var TempBlob: Codeunit "Temp Blob") Result: Text
    var
        InS: InStream;
        B: Byte;
        Ch: Char;
    begin
        case Host of
            'row':
                begin
                    Result := Format(Row.Data.Length(), 0, 9) + ':';
                    Row.Data.CreateInStream(InS);
                end;
            'temporary':
                begin
                    Result := Format(TempRow.Data.Length(), 0, 9) + ':';
                    TempRow.Data.CreateInStream(InS);
                end;
            'tempblob':
                begin
                    Result := Format(TempBlob.Length(), 0, 9) + ':';
                    TempBlob.CreateInStream(InS);
                end;
        end;
        while not InS.EOS() do begin
            InS.Read(B);
            Ch := B;
            if B in [33 .. 126] then
                Result += Format(Ch)
            else
                Result += '<' + Bytes.ByteHex(B) + '>';
        end;
    end;

    local procedure Cell(Host: Text; Script: Text)
    begin
        Checks.Observe(Script, Play(Host, Script));
    end;

    local procedure CellThatRaises(Host: Text; Script: Text)
    begin
        asserterror Play(Host, Script);
        Checks.ObserveError(Host + ' ' + Script);
    end;

    local procedure Initialize()
    var
        Row: Record "LT P89 Rec";
    begin
        Row.DeleteAll();
        Clear(Checks);
    end;
}
