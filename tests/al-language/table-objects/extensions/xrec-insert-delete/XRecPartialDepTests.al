// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tables "XA XRW ..." (78230-78240, 78243) and "XA XRW Log" (78241); their
//   extensions in XApp B (78245-78255, 78295), XApp C (78260, 78261, 78263), XApp D (78265, 78267) and this app (78286,
//   XRecPartialObjects.al); subscribers "XB XRW Subs" (78256) of XApp B
// Probe (al-runner issue 6924): what xRec holds in the insert and delete triggers of a table whose extensions are in
//   dependency apps (XApp B, C, D; the table in XApp A) and declare only some of the six insert and delete triggers: one
//   extension with only OnBeforeInsert, only OnInsert, only OnAfterInsert, only OnBeforeDelete, only OnDelete, only
//   OnAfterDelete, no trigger (a field only) or all six (the contrast); two extensions with mixed sets (B and C; B and this
//   app); three extensions (B, C, D) with mixed sets, without and with the same trigger in several extensions.
// Calls per table: Insert(true) and Insert(false) after Init, a field set, Validate(Name), SetRange(Name) and SetCurrentKey(Name);
//   Delete(true) and Delete(false) after Get, Validate(Name), a field change, SetRange(Name) and SetCurrentKey(Name); DeleteAll(true)
//   of two rows with SetFilter("Entry No.") and SetCurrentKey(Name); Insert(true) and Delete(true) with an
//   OnBeforeInsertEvent/OnBeforeDeleteEvent subscriber in XApp B that writes Rec (tests *_SubscriberWrites).
// Facts (BC 27.5, 28.5 and 29.0 gave the same values):
//   In every trigger that exists (the table's OnInsert/OnDelete and every declared extension trigger) xRec is a copy of Rec as
//   the caller passed it: the unsaved Validate and field change, the caller's filters and current key (xRec.Count counts with
//   those filters at that moment). DeleteAll(true): per row, xRec is the row as read, with the caller's filter and key. The
//   trigger set does not change this: one trigger, no trigger, some triggers or all six; one, two or three extensions.
//   A write to Rec in an extension's OnBeforeInsert/OnBeforeDelete is seen in Rec by the later triggers, never in xRec.
//   Insert(false) and Delete(false) run no table or extension trigger.
//   A subscriber's write in OnBeforeInsertEvent/OnBeforeDeleteEvent is seen in Rec, never in xRec, also when the extension
//   declares no trigger: xRec keeps the value Rec had before the subscriber ran.
//   Order: OnBeforeInsertEvent/OnBeforeDeleteEvent subscriber; the extensions' OnBefore triggers; the table's OnInsert/OnDelete;
//   the extensions' OnInsert/OnDelete; their OnAfter triggers. Extensions of different apps run in the order XApp B, D, C
//   (table "XA XRW Same3", in the CI app set).
// Not measured: Modify and Rename (other probes); a write to xRec or xRec := Rec in an extension (XRecMsMulti*Tests.al);
//   subscribers with Insert(false)/Delete(false); Insert and Delete of a normal record inside a TryFunction (the test session
//   runs with DisableWriteInsideTryFunctions).
// BC versions: 27, 28, 29

codeunit 78289 "LT XRW Dep Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XRW Log";

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure SeedBI(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW BI";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedI(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW I";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedAI(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW AI";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedBD(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW BD";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedD(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW D";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedAD(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW AD";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedNone(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW None";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedSix(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW Six";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedMix2(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW Mix2";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedMix3(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW Mix3";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedMixDM(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW MixDM";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedSame3(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XRW Same3";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    [Test]
    procedure DepBI_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BI";
        Stored: Record "XA XRW BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepBI_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BI";
        Stored: Record "XA XRW BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepBI_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BI";
        Stored: Record "XA XRW BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedBI(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepBI_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BI";
        Stored: Record "XA XRW BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedBI(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepBI_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BI";
        Stored: Record "XA XRW BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedBI(1, 10, 'A');
        SeedBI(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepBI_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BI";
        Stored: Record "XA XRW BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepBI_Delete_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BI";
        Stored: Record "XA XRW BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedBI(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepI_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW I";
        Stored: Record "XA XRW I";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepI_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW I";
        Stored: Record "XA XRW I";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepI_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW I";
        Stored: Record "XA XRW I";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedI(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepI_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW I";
        Stored: Record "XA XRW I";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedI(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepI_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW I";
        Stored: Record "XA XRW I";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedI(1, 10, 'A');
        SeedI(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepI_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW I";
        Stored: Record "XA XRW I";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepI_Delete_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW I";
        Stored: Record "XA XRW I";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedI(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepAI_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AI";
        Stored: Record "XA XRW AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepAI_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AI";
        Stored: Record "XA XRW AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepAI_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AI";
        Stored: Record "XA XRW AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedAI(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepAI_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AI";
        Stored: Record "XA XRW AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedAI(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepAI_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AI";
        Stored: Record "XA XRW AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedAI(1, 10, 'A');
        SeedAI(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepAI_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AI";
        Stored: Record "XA XRW AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepAI_Delete_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AI";
        Stored: Record "XA XRW AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedAI(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepBD_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BD";
        Stored: Record "XA XRW BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepBD_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BD";
        Stored: Record "XA XRW BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepBD_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BD";
        Stored: Record "XA XRW BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedBD(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepBD_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BD";
        Stored: Record "XA XRW BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedBD(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepBD_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BD";
        Stored: Record "XA XRW BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedBD(1, 10, 'A');
        SeedBD(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepBD_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BD";
        Stored: Record "XA XRW BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepBD_Delete_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW BD";
        Stored: Record "XA XRW BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedBD(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepD_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW D";
        Stored: Record "XA XRW D";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepD_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW D";
        Stored: Record "XA XRW D";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepD_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW D";
        Stored: Record "XA XRW D";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedD(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepD_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW D";
        Stored: Record "XA XRW D";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedD(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepD_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW D";
        Stored: Record "XA XRW D";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedD(1, 10, 'A');
        SeedD(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepD_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW D";
        Stored: Record "XA XRW D";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepD_Delete_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW D";
        Stored: Record "XA XRW D";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedD(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepAD_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AD";
        Stored: Record "XA XRW AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepAD_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AD";
        Stored: Record "XA XRW AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepAD_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AD";
        Stored: Record "XA XRW AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedAD(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepAD_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AD";
        Stored: Record "XA XRW AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedAD(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepAD_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AD";
        Stored: Record "XA XRW AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedAD(1, 10, 'A');
        SeedAD(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepAD_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AD";
        Stored: Record "XA XRW AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepAD_Delete_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW AD";
        Stored: Record "XA XRW AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedAD(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepNone_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW None";
        Stored: Record "XA XRW None";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepNone_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW None";
        Stored: Record "XA XRW None";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepNone_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW None";
        Stored: Record "XA XRW None";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedNone(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepNone_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW None";
        Stored: Record "XA XRW None";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedNone(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepNone_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW None";
        Stored: Record "XA XRW None";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedNone(1, 10, 'A');
        SeedNone(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepNone_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW None";
        Stored: Record "XA XRW None";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepNone_Delete_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW None";
        Stored: Record "XA XRW None";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedNone(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepSix_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Six";
        Stored: Record "XA XRW Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepSix_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Six";
        Stored: Record "XA XRW Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepSix_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Six";
        Stored: Record "XA XRW Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSix(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepSix_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Six";
        Stored: Record "XA XRW Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSix(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepSix_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Six";
        Stored: Record "XA XRW Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSix(1, 10, 'A');
        SeedSix(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepSix_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Six";
        Stored: Record "XA XRW Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepSix_Delete_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Six";
        Stored: Record "XA XRW Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSix(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepMix2_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix2";
        Stored: Record "XA XRW Mix2";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepMix2_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix2";
        Stored: Record "XA XRW Mix2";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepMix2_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix2";
        Stored: Record "XA XRW Mix2";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedMix2(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepMix2_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix2";
        Stored: Record "XA XRW Mix2";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedMix2(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepMix2_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix2";
        Stored: Record "XA XRW Mix2";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedMix2(1, 10, 'A');
        SeedMix2(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepMix3_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix3";
        Stored: Record "XA XRW Mix3";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepMix3_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix3";
        Stored: Record "XA XRW Mix3";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepMix3_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix3";
        Stored: Record "XA XRW Mix3";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedMix3(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepMix3_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix3";
        Stored: Record "XA XRW Mix3";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedMix3(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepMix3_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Mix3";
        Stored: Record "XA XRW Mix3";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedMix3(1, 10, 'A');
        SeedMix3(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepMixDM_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW MixDM";
        Stored: Record "XA XRW MixDM";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepMixDM_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW MixDM";
        Stored: Record "XA XRW MixDM";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepMixDM_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW MixDM";
        Stored: Record "XA XRW MixDM";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedMixDM(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepMixDM_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW MixDM";
        Stored: Record "XA XRW MixDM";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedMixDM(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepMixDM_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW MixDM";
        Stored: Record "XA XRW MixDM";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedMixDM(1, 10, 'A');
        SeedMixDM(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepSame3_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Same3";
        Stored: Record "XA XRW Same3";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepSame3_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Same3";
        Stored: Record "XA XRW Same3";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Finish();
    end;

    [Test]
    procedure DepSame3_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Same3";
        Stored: Record "XA XRW Same3";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSame3(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepSame3_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Same3";
        Stored: Record "XA XRW Same3";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSame3(1, 10, 'OLD');
        Row.Get(1);
        Row.Validate(Name, 'NEW');
        Row.Serial := 11;
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure DepSame3_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRW Same3";
        Stored: Record "XA XRW Same3";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSame3(1, 10, 'A');
        SeedSame3(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Finish();
    end;
}
