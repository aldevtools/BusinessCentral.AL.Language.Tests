// Scope: in-scope
// Fixtures used: XmlWriteMatrixObjects.al (rules and notation in its header).
// Probe (al-runner issue 10603): each writer alone, and every second writer behind no first writer, WriteText, Write(Integer) and
//   XmlAttribute.WriteTo. Measured on BC 28.5.
// BC versions: 27, 28, 29

codeunit 66971 "XWM Stream Writer Matrix Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Writers: Codeunit "XWM Writers";

    [Test]
    procedure EachWriterAlone_LengthAndByteOrderMark()
    // [SCENARIO] Into an empty Blob: the number of bytes of each writer and the length of its byte order mark (3 utf-8, 2 utf-16).
    begin
        One('W', 2, 0);
        One('B', 4, 0);
        One('D8', 48, 3);
        One('Dw', 52, 0);
        One('D16', 94, 2);
        One('Do', 46, 3);
        One('E', 11, 3);
        One('Co', 11, 3);
        One('Tx', 4, 3);
        One('Cd', 16, 3);
        One('Pi', 10, 3);
        One('At', 5, 0);
        One('Q', 873, 3);
        One('QC', 13, 0);
        One('M', 5, 0);
        One('P', 220, 2);
        One('CSV', 3, 0);
        One('FIX', 5, 0);
        // The length of a report depends on the app; only its mark is asserted.
        Assert.AreEqual(3, Writers.MarkLength(Writers.Alone('R', false)), 'R: byte order mark');
    end;

    [Test]
    procedure EachLongWriterAlone_LengthAndByteOrderMark()
    // [SCENARIO] The same for the long forms.
    begin
        Long('W', 2000, 0);
        Long('D8', 2050, 3);
        Long('Dw', 2054, 0);
        Long('D16', 4098, 2);
        Long('Do', 2048, 3);
        Long('E', 2010, 3);
        Long('Co', 2010, 3);
        Long('Tx', 2003, 3);
        Long('Cd', 2015, 3);
        Long('Pi', 2009, 3);
        Long('At', 2004, 0);
        Long('Q', 2872, 3);
        Long('QC', 2012, 0);
        Long('M', 2000, 0);
        Long('P', 4218, 2);
        Long('CSV', 2002, 0);
        Long('FIX', 2000, 0);
    end;

    [Test]
    procedure BehindNothing_EverySecondWriter()
    // [SCENARIO] Each writer on an empty Blob, then WriteText: where the stream stands behind it.
    begin
        Writers.BlobRow('N');
    end;

    [Test]
    procedure BehindWriteText_EverySecondWriter()
    // [SCENARIO] WriteText leaves the position behind its bytes.
    begin
        Writers.BlobRow('W');
    end;

    [Test]
    procedure BehindWriteInteger_EverySecondWriter()
    // [SCENARIO] Write(Integer) leaves the position behind its bytes.
    begin
        Writers.BlobRow('B');
    end;

    [Test]
    procedure BehindXmlAttribute_EverySecondWriter()
    // [SCENARIO] XmlAttribute.WriteTo leaves the position behind its bytes.
    begin
        Writers.BlobRow('At');
    end;

    local procedure One(Code: Text; Length: Integer; Mark: Integer)
    begin
        Alone(Code, false, Length, Mark);
    end;

    local procedure Long(Code: Text; Length: Integer; Mark: Integer)
    begin
        Alone(Code, true, Length, Mark);
    end;

    local procedure Alone(Code: Text; IsLong: Boolean; Length: Integer; Mark: Integer)
    var
        Data: Text;
    begin
        Data := Writers.Alone(Code, IsLong);
        Assert.AreEqual(Length, StrLen(Data), Code + ': bytes');
        Assert.AreEqual(Mark, Writers.MarkLength(Data), Code + ': byte order mark');
    end;
}
