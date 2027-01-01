// Split from BlobCopyStates.al (corpus restructure): the tests of this file that belong to objects/table/triggers/onmodify.

codeunit 50132 "LT BC3 Calls Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT BC3 Lib";

    // Mode 1: OnModify reads xRec into Seen, then writes 'trig' into Rec.
    // Mode 2: OnModify writes 'xx' into xRec, then reads Rec into Seen.
    local procedure ModifyTrigger(var Observer: Codeunit "Probe Observer"; S: Integer; Mode: Integer)
    var
        Src: Record "LT BC3 Row";
        P: Text;
    begin
        L.Reset();
        P := 'onmodify' + Format(Mode) + ' ' + L.StateName(S) + ' ';
        L.Prepare(Src, S, 31);
        Src.Mode := Mode;
        Src.Modify(true);
        Observer.Observe(P + 'seen', Src.Seen);
        Observer.Observe(P + 'src', L.Rd(Src));
        Observer.Observe(P + 'row', L.Stored(31));
    end;

    // Mode 3: OnInsert writes 'ins' into Rec.
    local procedure InsertTrigger(var Observer: Codeunit "Probe Observer"; S: Integer)
    var
        Src: Record "LT BC3 Row";
        P: Text;
    begin
        L.Reset();
        P := 'oninsert ' + L.StateName(S) + ' ';
        L.Prepare(Src, S, 32);
        Src.Mode := 3;
        Src.Insert(true);
        Observer.Observe(P + 'src', L.Rd(Src));
        Observer.Observe(P + 'row', L.Stored(32));
    end;

    [Test]
    procedure OnModify_Mode1_Ins()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModifyTrigger(Observer, 2, 1);
        Observer.Expect('onmodify1 ins seen', 'hv:alpha');
        Observer.Expect('onmodify1 ins src', 'hv:triga');
        Observer.Expect('onmodify1 ins row', 'hv: hv:triga');
        Observer.Verify();
    end;

    [Test]
    procedure OnModify_Mode1_Calc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModifyTrigger(Observer, 3, 1);
        Observer.Expect('onmodify1 calc seen', 'hv:alpha');
        Observer.Expect('onmodify1 calc src', 'hv:triga');
        Observer.Expect('onmodify1 calc row', 'hv: hv:triga');
        Observer.Verify();
    end;

    [Test]
    procedure OnModify_Mode1_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModifyTrigger(Observer, 4, 1);
        Observer.Expect('onmodify1 get seen', 'hv:');
        Observer.Expect('onmodify1 get src', 'hv:trig');
        Observer.Expect('onmodify1 get row', 'hv: hv:trig');
        Observer.Verify();
    end;

    [Test]
    procedure OnModify_Mode2_Ins()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModifyTrigger(Observer, 2, 2);
        Observer.Expect('onmodify2 ins seen', 'hv:alpha');
        Observer.Expect('onmodify2 ins src', 'hv:alpha');
        Observer.Expect('onmodify2 ins row', 'hv: hv:alpha');
        Observer.Verify();
    end;

    [Test]
    procedure OnModify_Mode2_Calc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModifyTrigger(Observer, 3, 2);
        Observer.Expect('onmodify2 calc seen', 'hv:alpha');
        Observer.Expect('onmodify2 calc src', 'hv:alpha');
        Observer.Expect('onmodify2 calc row', 'hv: hv:alpha');
        Observer.Verify();
    end;

    [Test]
    procedure OnModify_Mode2_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModifyTrigger(Observer, 4, 2);
        Observer.Expect('onmodify2 get seen', 'hv:');
        Observer.Expect('onmodify2 get src', 'hv:');
        Observer.Expect('onmodify2 get row', 'hv: hv:alpha');
        Observer.Verify();
    end;

    [Test]
    procedure OnInsert_Mem()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InsertTrigger(Observer, 1);
        Observer.Expect('oninsert mem src', 'hv:insha');
        Observer.Expect('oninsert mem row', 'hv: hv:insha');
        Observer.Verify();
    end;

    [Test]
    procedure OnInsert_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        InsertTrigger(Observer, 5);
        Observer.Expect('oninsert empty src', 'hv:ins');
        Observer.Expect('oninsert empty row', 'hv: hv:ins');
        Observer.Verify();
    end;
}
