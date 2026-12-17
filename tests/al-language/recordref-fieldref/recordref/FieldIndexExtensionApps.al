// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-fieldindex-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); "FIX XA Host BC", "BD", "DC" and "BDCM" (93970 to 93973, XApp A) and their table extensions
//   93987 to 93989 (XApp B), 54152 to 54154 (XApp C) and 54172 to 54174 (XApp D). Own objects 59258 and 59259.
// local object: which apps extend the table is what the tests measure.
// Probe (AL Runner issue 10886): in which order does RecordRef.FieldIndex(n) list the fields of a table that table extensions of two or more apps extend? A companion
//   of FieldIndexKeyOrder.al of corpus pull request 2321: there all extensions of a table are in one app.
// Every table has the fields 5, 1 and 3, declared in this order, and the key on 3. Every extension adds two fields, the higher number first. The letters in the
//   name of a table are the apps that extend it (M: this app).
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
// PREDICTED, not confirmed by a green run: 3, 5, 1 (the key, then the declared order), then the extensions in dependency order, each with its higher number first.
//   For XApp B and XApp D there is no ground; the prediction is XApp B.
// Not measured: two extensions of one app beside one of another app, Flow fields, a table extended by two apps that this app does not see.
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

    // All three and this app, which depends on XApp B and XApp C.
    [Test]
    procedure Order_BDCM()
    begin
        CheckOrder(Database::"FIX XA Host BDCM", '11', '3,5,1,93989,93988,54179,54178,54159,54158,59259,59258');
    end;
}
