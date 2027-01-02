// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonvalue/jsonvalue-asdatetime-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000)
// Probe (al-runner issue 11507): a blank DateTime that goes into JSON, through text and back, and is then inserted in a table. BC writes 0DT as
//   the text 0001-01-01T00:00:00.0000000, without a Z. Each test reads one text by one way as a DateTime, puts it in a record, inserts that record
//   in a temporary table and in the database table, and reads the stored value back.
//   Texts: midnight of 0001-01-01 with and without Z, decimals and offset; the date alone; the empty text; values close to it that are not blank
//   (1 millisecond, 1 second, 1 and 2 days later) and 1601-01-01.
//   The result line is 'text=<AsText>; dt=<the DateTime, Format 9> 0DT=<is it equal to 0DT>; temporary <the same after the temporary insert>;
//   stored <the same read back from the database>; end=<done, or the error text/code of the step that failed>'.
// Results: measured on 27.5, 28.5 and 29.0, the same on all three. Midnight of 0001-01-01 in UTC is 0DT, whatever the text around it, and can
//   be inserted; the date alone and the empty text raise the Conversion error of AsDateTime; every other value before 1753 is read, stays in a
//   temporary table and raises the error 'Cannot write the value ...' on the insert in the database. Two values to note: midnight of 0001-01-02
//   without a Z is not that day but a DateTime that Format 9 writes as 0000-01-01T00:00:00Z (not 0DT); midnight of 0001-01-01 with the offset
//   +02:00 raises no error and is 0001-01-01T22:00:00Z.
// Already pinned elsewhere: 0DT read back without going through text (P88DateTimeReadback.al, JsonTypedDateTimeRead.al), here too as a control
//   of the same steps; the text with Z through JsonObject.ReadFrom and AsDateTime and an insert (TestMinimumUtcDateTimeStorage.al,
//   Record_Insert_JsonMinimumUtcDateTime_ReadsBackBlank), not repeated here.
// Not measured: a session time zone other than the one of the test session, AsDate and AsTime, Evaluate of the same texts, Modify,
//   another time of day, a Z or an offset on 0001-01-02.
// BC versions: 27, 28, 29

codeunit 80394 "JSON BlankDateTime Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Text;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_NoZ_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01T00:00:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_NoZ3Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.000' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01T00:00:00.000');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_NoZ7Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.0000000' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01T00:00:00.0000000');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_Z7Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.0000000Z' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01T00:00:00.0000000Z');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000Z; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_OffsetZero_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00+00:00' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01T00:00:00+00:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00+00:00; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_OffsetPlus2_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00+02:00' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01T00:00:00+02:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00+02:00; dt=0001-01-01T22:00:00Z 0DT=No; temporary dt=0001-01-01T22:00:00Z 0DT=No; end=Cannot write the value 01/01/0001 10:00 PM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_OffsetMinus2_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00-02:00' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01T00:00:00-02:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00-02:00; dt=0001-01-01T02:00:00Z 0DT=No; temporary dt=0001-01-01T02:00:00Z 0DT=No; end=Cannot write the value 01/01/0001 02:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_DateOnly_Throws()
    // CLAIM: the JSON text '0001-01-01' through JsonObject.ReadFrom, Get and AsDateTime: the read raises an error.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01');
        Observer.Expect('result', 'text=0001-01-01; end=Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime./Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_EmptyText_Throws()
    // CLAIM: the JSON text '' through JsonObject.ReadFrom, Get and AsDateTime: the read raises an error.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '');
        Observer.Expect('result', 'text=; end=Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime./Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_OneMillisecond_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00.001' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01T00:00:00.001');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.001; dt=0001-01-01T00:00:00.001Z 0DT=No; temporary dt=0001-01-01T00:00:00.001Z 0DT=No; end=Cannot write the value 01/01/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_OneSecond_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:01' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-01T00:00:01');
        Observer.Expect('result', 'text=0001-01-01T00:00:01; dt=0001-01-01T00:00:01Z 0DT=No; temporary dt=0001-01-01T00:00:01Z 0DT=No; end=Cannot write the value 01/01/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_SecondDay_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-02T00:00:00' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-02T00:00:00');
        Observer.Expect('result', 'text=0001-01-02T00:00:00; dt=0000-01-01T00:00:00Z 0DT=No; temporary dt=0000-01-01T00:00:00Z 0DT=No; end=Cannot write the value 01/01/0000 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_ThirdDay_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-03T00:00:00' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '0001-01-03T00:00:00');
        Observer.Expect('result', 'text=0001-01-03T00:00:00; dt=0001-01-03T00:00:00Z 0DT=No; temporary dt=0001-01-03T00:00:00Z 0DT=No; end=Cannot write the value 01/03/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectReadFrom_Year1601_ReadsValueInsertThrows()
    // CLAIM: the JSON text '1601-01-01T00:00:00' through JsonObject.ReadFrom, Get and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectReadFrom', '1601-01-01T00:00:00');
        Observer.Expect('result', 'text=1601-01-01T00:00:00; dt=1601-01-01T00:00:00Z 0DT=No; temporary dt=1601-01-01T00:00:00Z 0DT=No; end=Cannot write the value 01/01/1601 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_Z_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00Z' through JsonObject.ReadFrom and GetDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:00Z');
        Observer.Expect('result', 'text=0001-01-01T00:00:00Z; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_NoZ_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00' through JsonObject.ReadFrom and GetDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_NoZ3Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.000' through JsonObject.ReadFrom and GetDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:00.000');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_NoZ7Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.0000000' through JsonObject.ReadFrom and GetDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:00.0000000');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_Z7Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.0000000Z' through JsonObject.ReadFrom and GetDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:00.0000000Z');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000Z; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_OffsetZero_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00+00:00' through JsonObject.ReadFrom and GetDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:00+00:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00+00:00; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_OffsetPlus2_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00+02:00' through JsonObject.ReadFrom and GetDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:00+02:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00+02:00; dt=0001-01-01T22:00:00Z 0DT=No; temporary dt=0001-01-01T22:00:00Z 0DT=No; end=Cannot write the value 01/01/0001 10:00 PM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_OffsetMinus2_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00-02:00' through JsonObject.ReadFrom and GetDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:00-02:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00-02:00; dt=0001-01-01T02:00:00Z 0DT=No; temporary dt=0001-01-01T02:00:00Z 0DT=No; end=Cannot write the value 01/01/0001 02:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_DateOnly_Throws()
    // CLAIM: the JSON text '0001-01-01' through JsonObject.ReadFrom and GetDateTime: the read raises an error.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01');
        Observer.Expect('result', 'text=0001-01-01; end=Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime./Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_EmptyText_Throws()
    // CLAIM: the JSON text '' through JsonObject.ReadFrom and GetDateTime: the read raises an error.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '');
        Observer.Expect('result', 'text=; end=Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime./Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_OneMillisecond_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00.001' through JsonObject.ReadFrom and GetDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:00.001');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.001; dt=0001-01-01T00:00:00.001Z 0DT=No; temporary dt=0001-01-01T00:00:00.001Z 0DT=No; end=Cannot write the value 01/01/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_OneSecond_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:01' through JsonObject.ReadFrom and GetDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-01T00:00:01');
        Observer.Expect('result', 'text=0001-01-01T00:00:01; dt=0001-01-01T00:00:01Z 0DT=No; temporary dt=0001-01-01T00:00:01Z 0DT=No; end=Cannot write the value 01/01/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_SecondDay_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-02T00:00:00' through JsonObject.ReadFrom and GetDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-02T00:00:00');
        Observer.Expect('result', 'text=0001-01-02T00:00:00; dt=0000-01-01T00:00:00Z 0DT=No; temporary dt=0000-01-01T00:00:00Z 0DT=No; end=Cannot write the value 01/01/0000 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_ThirdDay_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-03T00:00:00' through JsonObject.ReadFrom and GetDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '0001-01-03T00:00:00');
        Observer.Expect('result', 'text=0001-01-03T00:00:00; dt=0001-01-03T00:00:00Z 0DT=No; temporary dt=0001-01-03T00:00:00Z 0DT=No; end=Cannot write the value 01/03/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonObject_GetDateTime_Year1601_ReadsValueInsertThrows()
    // CLAIM: the JSON text '1601-01-01T00:00:00' through JsonObject.ReadFrom and GetDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ObjectGetDateTime', '1601-01-01T00:00:00');
        Observer.Expect('result', 'text=1601-01-01T00:00:00; dt=1601-01-01T00:00:00Z 0DT=No; temporary dt=1601-01-01T00:00:00Z 0DT=No; end=Cannot write the value 01/01/1601 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_Z_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00Z' through JsonValue.ReadFrom and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:00Z');
        Observer.Expect('result', 'text=0001-01-01T00:00:00Z; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_NoZ_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00' through JsonValue.ReadFrom and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_NoZ3Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.000' through JsonValue.ReadFrom and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:00.000');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_NoZ7Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.0000000' through JsonValue.ReadFrom and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:00.0000000');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_Z7Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.0000000Z' through JsonValue.ReadFrom and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:00.0000000Z');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000Z; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_OffsetZero_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00+00:00' through JsonValue.ReadFrom and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:00+00:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00+00:00; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_OffsetPlus2_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00+02:00' through JsonValue.ReadFrom and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:00+02:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00+02:00; dt=0001-01-01T22:00:00Z 0DT=No; temporary dt=0001-01-01T22:00:00Z 0DT=No; end=Cannot write the value 01/01/0001 10:00 PM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_OffsetMinus2_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00-02:00' through JsonValue.ReadFrom and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:00-02:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00-02:00; dt=0001-01-01T02:00:00Z 0DT=No; temporary dt=0001-01-01T02:00:00Z 0DT=No; end=Cannot write the value 01/01/0001 02:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_DateOnly_Throws()
    // CLAIM: the JSON text '0001-01-01' through JsonValue.ReadFrom and AsDateTime: the read raises an error.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01');
        Observer.Expect('result', 'text=0001-01-01; end=Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime./Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_EmptyText_Throws()
    // CLAIM: the JSON text '' through JsonValue.ReadFrom and AsDateTime: the read raises an error.
    begin
        Initialize();
        ReadText('ValueReadFrom', '');
        Observer.Expect('result', 'text=; end=Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime./Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_OneMillisecond_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00.001' through JsonValue.ReadFrom and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:00.001');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.001; dt=0001-01-01T00:00:00.001Z 0DT=No; temporary dt=0001-01-01T00:00:00.001Z 0DT=No; end=Cannot write the value 01/01/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_OneSecond_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:01' through JsonValue.ReadFrom and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-01T00:00:01');
        Observer.Expect('result', 'text=0001-01-01T00:00:01; dt=0001-01-01T00:00:01Z 0DT=No; temporary dt=0001-01-01T00:00:01Z 0DT=No; end=Cannot write the value 01/01/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_SecondDay_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-02T00:00:00' through JsonValue.ReadFrom and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-02T00:00:00');
        Observer.Expect('result', 'text=0001-01-02T00:00:00; dt=0000-01-01T00:00:00Z 0DT=No; temporary dt=0000-01-01T00:00:00Z 0DT=No; end=Cannot write the value 01/01/0000 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_ThirdDay_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-03T00:00:00' through JsonValue.ReadFrom and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ValueReadFrom', '0001-01-03T00:00:00');
        Observer.Expect('result', 'text=0001-01-03T00:00:00; dt=0001-01-03T00:00:00Z 0DT=No; temporary dt=0001-01-03T00:00:00Z 0DT=No; end=Cannot write the value 01/03/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueReadFrom_Year1601_ReadsValueInsertThrows()
    // CLAIM: the JSON text '1601-01-01T00:00:00' through JsonValue.ReadFrom and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('ValueReadFrom', '1601-01-01T00:00:00');
        Observer.Expect('result', 'text=1601-01-01T00:00:00; dt=1601-01-01T00:00:00Z 0DT=No; temporary dt=1601-01-01T00:00:00Z 0DT=No; end=Cannot write the value 01/01/1601 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_Z_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00Z' through JsonValue.SetValue of the text and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:00Z');
        Observer.Expect('result', 'text=0001-01-01T00:00:00Z; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_NoZ_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00' through JsonValue.SetValue of the text and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_NoZ3Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.000' through JsonValue.SetValue of the text and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:00.000');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_NoZ7Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.0000000' through JsonValue.SetValue of the text and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:00.0000000');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_Z7Decimals_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00.0000000Z' through JsonValue.SetValue of the text and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:00.0000000Z');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000Z; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_OffsetZero_ReadsBlankAndStores()
    // CLAIM: the JSON text '0001-01-01T00:00:00+00:00' through JsonValue.SetValue of the text and AsDateTime: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:00+00:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00+00:00; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_OffsetPlus2_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00+02:00' through JsonValue.SetValue of the text and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:00+02:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00+02:00; dt=0001-01-01T22:00:00Z 0DT=No; temporary dt=0001-01-01T22:00:00Z 0DT=No; end=Cannot write the value 01/01/0001 10:00 PM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_OffsetMinus2_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00-02:00' through JsonValue.SetValue of the text and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:00-02:00');
        Observer.Expect('result', 'text=0001-01-01T00:00:00-02:00; dt=0001-01-01T02:00:00Z 0DT=No; temporary dt=0001-01-01T02:00:00Z 0DT=No; end=Cannot write the value 01/01/0001 02:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_DateOnly_Throws()
    // CLAIM: the JSON text '0001-01-01' through JsonValue.SetValue of the text and AsDateTime: the read raises an error.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01');
        Observer.Expect('result', 'text=0001-01-01; end=Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime./Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_EmptyText_Throws()
    // CLAIM: the JSON text '' through JsonValue.SetValue of the text and AsDateTime: the read raises an error.
    begin
        Initialize();
        ReadText('SetValueText', '');
        Observer.Expect('result', 'text=; end=Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavJsonValue to Microsoft.Dynamics.Nav.Runtime.NavDateTime./Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_OneMillisecond_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:00.001' through JsonValue.SetValue of the text and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:00.001');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.001; dt=0001-01-01T00:00:00.001Z 0DT=No; temporary dt=0001-01-01T00:00:00.001Z 0DT=No; end=Cannot write the value 01/01/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_OneSecond_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-01T00:00:01' through JsonValue.SetValue of the text and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-01T00:00:01');
        Observer.Expect('result', 'text=0001-01-01T00:00:01; dt=0001-01-01T00:00:01Z 0DT=No; temporary dt=0001-01-01T00:00:01Z 0DT=No; end=Cannot write the value 01/01/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_SecondDay_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-02T00:00:00' through JsonValue.SetValue of the text and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-02T00:00:00');
        Observer.Expect('result', 'text=0001-01-02T00:00:00; dt=0000-01-01T00:00:00Z 0DT=No; temporary dt=0000-01-01T00:00:00Z 0DT=No; end=Cannot write the value 01/01/0000 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_ThirdDay_ReadsValueInsertThrows()
    // CLAIM: the JSON text '0001-01-03T00:00:00' through JsonValue.SetValue of the text and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('SetValueText', '0001-01-03T00:00:00');
        Observer.Expect('result', 'text=0001-01-03T00:00:00; dt=0001-01-03T00:00:00Z 0DT=No; temporary dt=0001-01-03T00:00:00Z 0DT=No; end=Cannot write the value 01/03/0001 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_SetValueText_Year1601_ReadsValueInsertThrows()
    // CLAIM: the JSON text '1601-01-01T00:00:00' through JsonValue.SetValue of the text and AsDateTime: the DateTime is a value that is not 0DT, and the insert in a database table raises an error.
    begin
        Initialize();
        ReadText('SetValueText', '1601-01-01T00:00:00');
        Observer.Expect('result', 'text=1601-01-01T00:00:00; dt=1601-01-01T00:00:00Z 0DT=No; temporary dt=1601-01-01T00:00:00Z 0DT=No; end=Cannot write the value 01/01/1601 12:00 AM to the field DateTime Field in the table ALT Universal because the value is either too long or the content is invalid./NDBCS:BadCSideData');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectNoText_BlankVariable_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime variable through JsonObject.Add, read back without going through text: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankVariable('ObjectNoText');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectNoText_BlankField_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime field of a record through JsonObject.Add, read back without going through text: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankField('ObjectNoText');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectWriteRead_BlankVariable_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime variable through JsonObject.Add, WriteTo a text and ReadFrom: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankVariable('ObjectWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectWriteRead_BlankField_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime field of a record through JsonObject.Add, WriteTo a text and ReadFrom: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankField('ObjectWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ArrayWriteRead_BlankVariable_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime variable through JsonArray.Add, WriteTo a text and ReadFrom: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankVariable('ArrayWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ArrayWriteRead_BlankField_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime field of a record through JsonArray.Add, WriteTo a text and ReadFrom: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankField('ArrayWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueWriteRead_BlankVariable_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime variable through JsonValue.SetValue, WriteTo a text and ReadFrom: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankVariable('ValueWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ValueWriteRead_BlankField_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime field of a record through JsonValue.SetValue, WriteTo a text and ReadFrom: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankField('ValueWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_NestedWriteRead_BlankVariable_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime variable through JsonObject.Add in an object of an array, WriteTo a text and ReadFrom: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankVariable('NestedWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_NestedWriteRead_BlankField_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime field of a record through JsonObject.Add in an object of an array, WriteTo a text and ReadFrom: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankField('NestedWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_StreamWriteRead_BlankVariable_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime variable through JsonObject.Add, WriteTo an OutStream and ReadFrom an InStream: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankVariable('StreamWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_StreamWriteRead_BlankField_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime field of a record through JsonObject.Add, WriteTo an OutStream and ReadFrom an InStream: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankField('StreamWriteRead');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_AsTextSetValue_BlankVariable_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime variable through JsonValue.SetValue, AsText and SetValue of that text: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankVariable('AsTextSetValue');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_AsTextSetValue_BlankField_ReadsBlankAndStores()
    // CLAIM: 0DT from a DateTime field of a record through JsonValue.SetValue, AsText and SetValue of that text: the DateTime is 0DT and can be inserted.
    begin
        Initialize();
        ReadBlankField('AsTextSetValue');
        Observer.Expect('result', 'text=0001-01-01T00:00:00.0000000; dt= 0DT=Yes; temporary dt= 0DT=Yes; stored dt= 0DT=Yes; end=done');
        Observer.Verify();
    end;

    [Test]
    procedure JsonValue_AsDateTime_ObjectWriteRead_OrdinaryValue_ReadsValueAndStores()
    // CLAIM: the control 2024-02-29T12:34:56.123Z through JsonObject.Add, WriteTo a text and ReadFrom: the DateTime is a value that is not 0DT and can be inserted.
    begin
        Initialize();
        ReadTyped('ObjectWriteRead', CreateDateTime(20240229D, 123456T) + 123);
        Observer.Expect('result', 'text=2024-02-29T12:34:56.1230000Z; dt=2024-02-29T12:34:56.123Z 0DT=No; temporary dt=2024-02-29T12:34:56.123Z 0DT=No; stored dt=2024-02-29T12:34:56.123Z 0DT=No; end=done');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "ALT Universal";
    begin
        Row.DeleteAll();
        Clear(Observer);
        Log := '';
    end;

    // Every way runs under asserterror, so an error of any step ends in the result line; the last step raises 'done'.
    local procedure ReadText(Route: Text; JsonText: Text)
    begin
        asserterror RunText(Route, JsonText);
        ObserveResult();
    end;

    local procedure ReadBlankVariable(Route: Text)
    var
        Blank: DateTime;
    begin
        ReadTyped(Route, Blank);
    end;

    local procedure ReadBlankField(Route: Text)
    var
        Row: Record "ALT Universal";
    begin
        asserterror RunField(Route, Row);
        ObserveResult();
    end;

    local procedure ReadTyped(Route: Text; Value: DateTime)
    begin
        asserterror RunTyped(Route, Value);
        ObserveResult();
    end;

    local procedure ObserveResult()
    begin
        if GetLastErrorText() = 'done' then
            Log += 'end=done'
        else
            Log += 'end=' + GetLastErrorText() + '/' + GetLastErrorCode();
        ClearLastError();
        Observer.Observe('result', Log);
    end;

    local procedure RunText(Route: Text; JsonText: Text)
    var
        O: JsonObject;
        T: JsonToken;
        V: JsonValue;
    begin
        case Route of
            'ObjectReadFrom', 'ObjectGetDateTime':
                begin
                    O.ReadFrom('{"stamp":"' + JsonText + '"}');
                    O.Get('stamp', T);
                    V := T.AsValue();
                end;
            'ValueReadFrom':
                V.ReadFrom('"' + JsonText + '"');
            'SetValueText':
                V.SetValue(JsonText);
            else
                Error('unknown way %1', Route);
        end;
        Log += 'text=' + V.AsText() + '; ';
        if Route = 'ObjectGetDateTime' then
            Store(O.GetDateTime('stamp'))
        else
            Store(V.AsDateTime());
    end;

    // The value goes into the JSON as a field of a record, not as a variable.
    local procedure RunField(Route: Text; Row: Record "ALT Universal")
    var
        O: JsonObject;
        A: JsonArray;
        V: JsonValue;
    begin
        case Route of
            'ArrayWriteRead':
                A.Add(Row."DateTime Field");
            'ValueWriteRead', 'AsTextSetValue':
                V.SetValue(Row."DateTime Field");
            else
                O.Add('stamp', Row."DateTime Field");
        end;
        ReadBack(Route, O, A, V);
    end;

    local procedure RunTyped(Route: Text; Value: DateTime)
    var
        O: JsonObject;
        A: JsonArray;
        V: JsonValue;
    begin
        case Route of
            'ArrayWriteRead':
                A.Add(Value);
            'ValueWriteRead', 'AsTextSetValue':
                V.SetValue(Value);
            else
                O.Add('stamp', Value);
        end;
        ReadBack(Route, O, A, V);
    end;

    local procedure ReadBack(Route: Text; O: JsonObject; A: JsonArray; V: JsonValue)
    var
        Row: Record "ALT Universal" temporary;
        O2: JsonObject;
        Outer: JsonObject;
        A2: JsonArray;
        T: JsonToken;
        V2: JsonValue;
        OutS: OutStream;
        InS: InStream;
        Txt: Text;
    begin
        case Route of
            'ObjectNoText':
                O.Get('stamp', T);
            'ObjectWriteRead':
                begin
                    O.WriteTo(Txt);
                    O2.ReadFrom(Txt);
                    O2.Get('stamp', T);
                end;
            'ArrayWriteRead':
                begin
                    A.WriteTo(Txt);
                    A2.ReadFrom(Txt);
                    A2.Get(0, T);
                end;
            'ValueWriteRead':
                begin
                    V.WriteTo(Txt);
                    V2.ReadFrom(Txt);
                    T := V2.AsToken();
                end;
            'NestedWriteRead':
                begin
                    A.Add(O);
                    Outer.Add('rows', A);
                    Outer.WriteTo(Txt);
                    O2.ReadFrom(Txt);
                    O2.SelectToken('rows[0].stamp', T);
                end;
            'StreamWriteRead':
                begin
                    Row."Blob Field".CreateOutStream(OutS, TextEncoding::UTF8);
                    O.WriteTo(OutS);
                    Row."Blob Field".CreateInStream(InS, TextEncoding::UTF8);
                    O2.ReadFrom(InS);
                    O2.Get('stamp', T);
                end;
            'AsTextSetValue':
                begin
                    V2.SetValue(V.AsText());
                    T := V2.AsToken();
                end;
            else
                Error('unknown way %1', Route);
        end;
        Log += 'text=' + T.AsValue().AsText() + '; ';
        Store(T.AsValue().AsDateTime());
    end;

    local procedure Store(Value: DateTime)
    var
        TempRow: Record "ALT Universal" temporary;
        Row: Record "ALT Universal";
    begin
        Log += Show(Value) + '; ';
        TempRow."Entry No." := 7;
        TempRow."DateTime Field" := Value;
        TempRow.Insert(false);
        Clear(TempRow);
        TempRow.Get(7);
        Log += 'temporary ' + Show(TempRow."DateTime Field") + '; ';
        Row."Entry No." := 7;
        Row."DateTime Field" := Value;
        Row.Insert(false);
        Clear(Row);
        Row.Get(7);
        Log += 'stored ' + Show(Row."DateTime Field") + '; ';
        Error('done');
    end;

    local procedure Show(Value: DateTime): Text
    begin
        exit('dt=' + Format(Value, 0, 9) + ' 0DT=' + Format(Value = 0DT));
    end;
}
