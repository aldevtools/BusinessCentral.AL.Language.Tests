// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-fieldindex-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); "FIX XA Host BC", "BD", "DC", "BDCM", "BB", "AAB", "BB2", "AA" and "AA2"
//   (93970 to 93977 and 93968, XApp A) and their table extensions 93971 to 93977 (XApp A), 93985, 93987 to 93989, 54133, 54135, 54137 and 79958
//   (XApp B), 54152 to 54154 (XApp C) and 54172 to 54174 (XApp D). Own objects 59258 and 59259.
// local object: which apps extend the table is what the tests measure.
// Probe (AL Runner issue 10886): in which order does RecordRef.FieldIndex(n) list the fields of a table that table extensions of two or more apps extend? A companion
//   of FieldIndexKeyOrder.al of corpus pull request 2321: there all extensions of a table are in one app.
// Every table has the fields 5, 1 and 3, declared in this order, and the key on 3. Every extension of BC, BD, DC and BDCM adds two fields, the higher
//   number first; the extensions of the other tables add one field each, or none. The letters in the name of a table are the apps that extend it
//   (M: this app).
// Each cell reads FieldCount (count) and the Number of FieldIndex(1) to FieldIndex(FieldCount), joined by commas (order).
// The candidate rules for the order of the apps, each with another result over the four cells:
//   rule                                   BC    BD    DC    BDCM
//   dependency order, B before D           B,C   B,D   D,C   B,D,C,M
//   publish order of CI                    B,C   D,B   D,C   D,B,C,M
//   app id                                 C,B   B,D   C,D   C,M,B,D
//   app name                               B,C   B,D   C,D   M,B,C,D
//   publisher                              C,B   D,B   C,D   M,C,D,B
//   object id of the extension             C,B   D,B   C,D   C,D,M,B
//   Where the fields go by number, the lower one of an app comes first.
// MEASURED, the same on 27.5, 28.5 and 29.0, for the six cells BC, BD, DC, BB, AAB and BDCM: 3, 5, 1 (the key, then the declared order),
//   then the extensions in dependency order, each with its higher number first. For XApp B and XApp D, which no dependency orders, XApp B
//   comes first.
// Cells of al-runner pull request 10899, review round 1, also measured: BB, a table of XApp A with two extensions of XApp B in one file,
//   the higher id first with the higher field number (by place: 54139, 54138; by number or id: 54138, 54139); AAB, a table of XApp A with
//   two such extensions of XApp A (93979, 93978) and one of XApp B that adds no field. BB is not by place (54138, 54139); AAB is by place
//   in the file, as within one app (93979, 93978), or by the higher id or the higher number first.
// PREDICTED, three cells of corpus pull request 2369, review round 1, not run yet:
//   BB2: like BB, but the lower id (54133) adds the higher number (54135), and the higher id (93985, first in the file) adds 54134.
//     By id: 54135, 54134; by number or by place: 54134, 54135. Predicted by id, as for the enum extensions of one app
//     (EnumExtensionAppsOrder.al of this pull request).
//   AA: the control of AAB, the same two extensions of XApp A and none of XApp B. Predicted as AAB: 93977, 93976.
//   AA2: three extensions of XApp A, in the file 93972 (adds 93973), 93971 (adds 93975), 93973 (adds 93974).
//     rule                     AA2
//     place in the file        93973,93975,93974
//     higher id first          93974,93973,93975
//     lower id first           93975,93973,93974
//     lower number first       93973,93974,93975
//     higher number first      93975,93974,93973
//     Predicted by place, as within one app (FieldIndexKeyOrder.al, ThreeExtensions).
// Not measured: two extensions of one app beside one of another app that adds fields, Flow fields, a table extended by two apps that this
//   app does not see.
// BC versions: 27, 28, 29 by CI

tableextension 59258 "FIX Main Ext BDCM" extends "FIX XA Host BDCM"
{
    fields
    {
        field(59259; "FIX Main High"; Integer) { DataClassification = SystemMetadata; }
        field(59258; "FIX Main Low"; Integer) { DataClassification = SystemMetadata; }
    }
}

codeunit 59259 "FIX Extension Apps Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure CheckOrder(TableNo: Integer; ExpectedCount: Text; ExpectedOrder: Text)
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Numbers: Text;
        i: Integer;
    begin
        RR.Open(TableNo);
        for i := 1 to RR.FieldCount() do begin
            if i > 1 then
                Numbers += ',';
            Numbers += Format(RR.FieldIndex(i).Number(), 0, 9);
        end;
        Observer.Observe('count', Format(RR.FieldCount(), 0, 9));
        Observer.Observe('order', Numbers);
        Observer.Expect('count', ExpectedCount);
        Observer.Expect('order', ExpectedOrder);
        Observer.Verify();
    end;

    // XApp B and XApp C, which depends on XApp B.
    [Test]
    procedure Order_BC()
    begin
        CheckOrder(Database::"FIX XA Host BC", '7', '3,5,1,93989,93988,54159,54158');
    end;

    // XApp B and XApp D, which do not depend on each other.
    [Test]
    procedure Order_BD()
    begin
        CheckOrder(Database::"FIX XA Host BD", '7', '3,5,1,93989,93988,54179,54178');
    end;

    // XApp D and XApp C, which depends on XApp D.
    [Test]
    procedure Order_DC()
    begin
        CheckOrder(Database::"FIX XA Host DC", '7', '3,5,1,54179,54178,54159,54158');
    end;

    // Two extensions of XApp B on a table of XApp A.
    [Test]
    procedure Order_BB()
    // CLAIM: the two extensions of XApp B do not go by their place in the file: 54138 (extension 54135, second in the file) comes
    // before 54139 (extension 79958, first in the file). Measured alike on 27.5, 28.5 and 29.0. Whether that is the lower object id
    // of the extension or the lower field number, this cell does not tell: both give 54138 first. Order_BB2 tells.
    begin
        CheckOrder(Database::"FIX XA Host BB", '5', '3,5,1,54138,54139');
    end;

    // Two extensions of XApp A and one of XApp B that adds no field.
    [Test]
    procedure Order_AAB()
    // CLAIM: an extension of another app that adds no field does not change the order of the other two. Order_AA is the control.
    begin
        CheckOrder(Database::"FIX XA Host AAB", '5', '3,5,1,93979,93978');
    end;

    // All three and this app, which depends on XApp B and XApp C.
    [Test]
    procedure Order_BDCM()
    begin
        CheckOrder(Database::"FIX XA Host BDCM", '11', '3,5,1,93989,93988,54179,54178,54159,54158,59259,59258');
    end;

    // Two extensions of XApp B on a table of XApp A, the lower id with the higher field number.
    [Test]
    procedure Order_BB2()
    // CLAIM: the two extensions of XApp B go by object id: 54135 (extension 54133) before 54134 (extension 93985, first in the file).
    // PREDICTED, not run yet.
    begin
        CheckOrder(Database::"FIX XA Host BB2", '5', '3,5,1,54135,54134');
    end;

    // Two extensions of XApp A, as for "FIX XA Host AAB", and none of XApp B.
    [Test]
    procedure Order_AA()
    // CLAIM: without the fieldless extension of XApp B, the order is that of Order_AAB. PREDICTED, not run yet.
    begin
        CheckOrder(Database::"FIX XA Host AA", '5', '3,5,1,93977,93976');
    end;

    // Three extensions of XApp A whose place, id and field number each give another order.
    [Test]
    procedure Order_AA2()
    // CLAIM: three extensions of the table's own app go by their place in the file. PREDICTED, not run yet.
    begin
        CheckOrder(Database::"FIX XA Host AA2", '6', '3,5,1,93973,93975,93974');
    end;
}
