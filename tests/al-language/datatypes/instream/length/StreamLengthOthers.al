// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/outstream/outstream-write-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT PnE Stream Rec (72526), LT OutIn Helper (71752)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Pins OutStream.Write(Value, Length) and InStream.Read(var Value, Length) for Char, Decimal, Guid, Option: per case the Write return or error, the bytes in the blob, and a read of the same Length (return or error, value, EOS, position) followed by a second read at the end of the stream.
// BC versions: 29 (27 and 28 by CI)

codeunit 67861 "LT Q Stream Len Oth"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure W_Char(var O: OutStream; V: Char; WL: Integer; var Ret: Integer)
    begin
        if WL < 0 then
            Ret := O.Write(V)
        else
            Ret := O.Write(V, WL);
    end;

    [TryFunction]
    local procedure R_Char(var I: InStream; var V: Char; RL: Integer; var Ret: Integer)
    begin
        if RL < 0 then
            Ret := I.Read(V)
        else
            Ret := I.Read(V, RL);
    end;

    local procedure Do_Char(var Observer: Codeunit "Probe Observer"; Id: Text; V: Char; WL: Integer; RL: Integer)
    var
        Helper: Codeunit "LT OutIn Helper";
        Rec: Record "LT PnE Stream Rec";
        Out: OutStream;
        Ins: InStream;
        R: Char;
        Ret: Integer;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        if W_Char(Out, V, WL, Ret) then
            Observer.Observe(Id + '_wret', Format(Ret))
        else
            Observer.ObserveError(Id + '_w');
        Rec.Modify();
        Observer.Observe(Id + '_bytes', Helper.Dump(Rec));
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(Ins);
        if R_Char(Ins, R, RL, Ret) then
            Observer.Observe(Id + '_rd', Format(Ret) + '/' + Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()))
        else begin
            Observer.ObserveError(Id + '_r');
            Observer.Observe(Id + '_rval', Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()));
        end;
        if R_Char(Ins, R, RL, Ret) then
            Observer.Observe(Id + '_rd2', Format(Ret) + '/' + Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()))
        else
            Observer.ObserveError(Id + '_r2');
    end;

    [TryFunction]
    local procedure W_Decimal(var O: OutStream; V: Decimal; WL: Integer; var Ret: Integer)
    begin
        if WL < 0 then
            Ret := O.Write(V)
        else
            Ret := O.Write(V, WL);
    end;

    [TryFunction]
    local procedure R_Decimal(var I: InStream; var V: Decimal; RL: Integer; var Ret: Integer)
    begin
        if RL < 0 then
            Ret := I.Read(V)
        else
            Ret := I.Read(V, RL);
    end;

    local procedure Do_Decimal(var Observer: Codeunit "Probe Observer"; Id: Text; V: Decimal; WL: Integer; RL: Integer)
    var
        Helper: Codeunit "LT OutIn Helper";
        Rec: Record "LT PnE Stream Rec";
        Out: OutStream;
        Ins: InStream;
        R: Decimal;
        Ret: Integer;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        if W_Decimal(Out, V, WL, Ret) then
            Observer.Observe(Id + '_wret', Format(Ret))
        else
            Observer.ObserveError(Id + '_w');
        Rec.Modify();
        Observer.Observe(Id + '_bytes', Helper.Dump(Rec));
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(Ins);
        if R_Decimal(Ins, R, RL, Ret) then
            Observer.Observe(Id + '_rd', Format(Ret) + '/' + Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()))
        else begin
            Observer.ObserveError(Id + '_r');
            Observer.Observe(Id + '_rval', Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()));
        end;
        if R_Decimal(Ins, R, RL, Ret) then
            Observer.Observe(Id + '_rd2', Format(Ret) + '/' + Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()))
        else
            Observer.ObserveError(Id + '_r2');
    end;

    [TryFunction]
    local procedure W_Guid(var O: OutStream; V: Guid; WL: Integer; var Ret: Integer)
    begin
        if WL < 0 then
            Ret := O.Write(V)
        else
            Ret := O.Write(V, WL);
    end;

    [TryFunction]
    local procedure R_Guid(var I: InStream; var V: Guid; RL: Integer; var Ret: Integer)
    begin
        if RL < 0 then
            Ret := I.Read(V)
        else
            Ret := I.Read(V, RL);
    end;

    local procedure Do_Guid(var Observer: Codeunit "Probe Observer"; Id: Text; V: Guid; WL: Integer; RL: Integer)
    var
        Helper: Codeunit "LT OutIn Helper";
        Rec: Record "LT PnE Stream Rec";
        Out: OutStream;
        Ins: InStream;
        R: Guid;
        Ret: Integer;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        if W_Guid(Out, V, WL, Ret) then
            Observer.Observe(Id + '_wret', Format(Ret))
        else
            Observer.ObserveError(Id + '_w');
        Rec.Modify();
        Observer.Observe(Id + '_bytes', Helper.Dump(Rec));
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(Ins);
        if R_Guid(Ins, R, RL, Ret) then
            Observer.Observe(Id + '_rd', Format(Ret) + '/' + Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()))
        else begin
            Observer.ObserveError(Id + '_r');
            Observer.Observe(Id + '_rval', Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()));
        end;
        if R_Guid(Ins, R, RL, Ret) then
            Observer.Observe(Id + '_rd2', Format(Ret) + '/' + Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()))
        else
            Observer.ObserveError(Id + '_r2');
    end;

    [TryFunction]
    local procedure W_Option(var O: OutStream; V: Option A,B,C; WL: Integer; var Ret: Integer)
    begin
        if WL < 0 then
            Ret := O.Write(V)
        else
            Ret := O.Write(V, WL);
    end;

    [TryFunction]
    local procedure R_Option(var I: InStream; var V: Option A,B,C; RL: Integer; var Ret: Integer)
    begin
        if RL < 0 then
            Ret := I.Read(V)
        else
            Ret := I.Read(V, RL);
    end;

    local procedure Do_Option(var Observer: Codeunit "Probe Observer"; Id: Text; V: Option A,B,C; WL: Integer; RL: Integer)
    var
        Helper: Codeunit "LT OutIn Helper";
        Rec: Record "LT PnE Stream Rec";
        Out: OutStream;
        Ins: InStream;
        R: Option A,B,C;
        Ret: Integer;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        if W_Option(Out, V, WL, Ret) then
            Observer.Observe(Id + '_wret', Format(Ret))
        else
            Observer.ObserveError(Id + '_w');
        Rec.Modify();
        Observer.Observe(Id + '_bytes', Helper.Dump(Rec));
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(Ins);
        if R_Option(Ins, R, RL, Ret) then
            Observer.Observe(Id + '_rd', Format(Ret) + '/' + Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()))
        else begin
            Observer.ObserveError(Id + '_r');
            Observer.Observe(Id + '_rval', Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()));
        end;
        if R_Option(Ins, R, RL, Ret) then
            Observer.Observe(Id + '_rd2', Format(Ret) + '/' + Format(R) + '/' + Format(Ins.EOS()) + '/' + Format(Ins.Position()))
        else
            Observer.ObserveError(Id + '_r2');
    end;

    [Test]
    procedure Char_WriteReadLength_1()
    var
        Observer: Codeunit "Probe Observer";
        V: Char;
    begin
        V := 65;
        Do_Char(Observer, 'n65', V, -1, -1);
        V := 65;
        Do_Char(Observer, 'w1', V, 1, 1);
        V := 65;
        Do_Char(Observer, 'w2', V, 2, 2);
        Observer.Expect('n65_wret', '1');
        Observer.Expect('n65_bytes', '1:41');
        Observer.Expect('n65_rd', '1/A/Yes/2');
        Observer.Expect('n65_rd2', '0/\u0000/Yes/2');
        Observer.Expect('w1_wret', '1');
        Observer.Expect('w1_bytes', '1:41');
        Observer.Expect('w1_rd', '1/A/Yes/2');
        Observer.Expect('w1_rd2', '0/\u0000/Yes/2');
        Observer.Expect('w2_w|text', 'An invalid length 2 was specified in stream function. 1 was expected.');
        Observer.Expect('w2_w|code', 'InvalidStreamLength');
        Observer.Expect('w2_bytes', '0:');
        Observer.Expect('w2_r|text', 'An invalid length 2 was specified in stream function. 1 was expected.');
        Observer.Expect('w2_r|code', 'InvalidStreamLength');
        Observer.Expect('w2_rval', '\u0000/Yes/1');
        Observer.Expect('w2_r2|text', 'An invalid length 2 was specified in stream function. 1 was expected.');
        Observer.Expect('w2_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Char_WriteReadLength_2()
    var
        Observer: Codeunit "Probe Observer";
        V: Char;
    begin
        V := 65;
        Do_Char(Observer, 'w0', V, 0, 0);
        V := 65;
        Do_Char(Observer, 'r2', V, -1, 2);
        V := 65;
        Do_Char(Observer, 'r0', V, -1, 0);
        Observer.Expect('w0_w|text', 'An invalid length 0 was specified in stream function. 1 was expected.');
        Observer.Expect('w0_w|code', 'InvalidStreamLength');
        Observer.Expect('w0_bytes', '0:');
        Observer.Expect('w0_r|text', 'An invalid length 0 was specified in stream function. 1 was expected.');
        Observer.Expect('w0_r|code', 'InvalidStreamLength');
        Observer.Expect('w0_rval', '\u0000/Yes/1');
        Observer.Expect('w0_r2|text', 'An invalid length 0 was specified in stream function. 1 was expected.');
        Observer.Expect('w0_r2|code', 'InvalidStreamLength');
        Observer.Expect('r2_wret', '1');
        Observer.Expect('r2_bytes', '1:41');
        Observer.Expect('r2_r|text', 'An invalid length 2 was specified in stream function. 1 was expected.');
        Observer.Expect('r2_r|code', 'InvalidStreamLength');
        Observer.Expect('r2_rval', '\u0000/No/1');
        Observer.Expect('r2_r2|text', 'An invalid length 2 was specified in stream function. 1 was expected.');
        Observer.Expect('r2_r2|code', 'InvalidStreamLength');
        Observer.Expect('r0_wret', '1');
        Observer.Expect('r0_bytes', '1:41');
        Observer.Expect('r0_r|text', 'An invalid length 0 was specified in stream function. 1 was expected.');
        Observer.Expect('r0_r|code', 'InvalidStreamLength');
        Observer.Expect('r0_rval', '\u0000/No/1');
        Observer.Expect('r0_r2|text', 'An invalid length 0 was specified in stream function. 1 was expected.');
        Observer.Expect('r0_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_WriteReadLength_1()
    var
        Observer: Codeunit "Probe Observer";
        V: Decimal;
    begin
        V := -12.5;
        Do_Decimal(Observer, 'nneg', V, -1, -1);
        V := -12.5;
        Do_Decimal(Observer, 'w12', V, 12, 12);
        V := -12.5;
        Do_Decimal(Observer, 'w8', V, 8, 8);
        Observer.Expect('nneg_wret', '12');
        Observer.Expect('nneg_bytes', '12:C10000000000000050120000');
        Observer.Expect('nneg_rd', '12/-12.5/Yes/13');
        Observer.Expect('nneg_rd2', '0/0/Yes/13');
        Observer.Expect('w12_wret', '12');
        Observer.Expect('w12_bytes', '12:C10000000000000050120000');
        Observer.Expect('w12_rd', '12/-12.5/Yes/13');
        Observer.Expect('w12_rd2', '0/0/Yes/13');
        Observer.Expect('w8_w|text', 'An invalid length 8 was specified in stream function. 12 was expected.');
        Observer.Expect('w8_w|code', 'InvalidStreamLength');
        Observer.Expect('w8_bytes', '0:');
        Observer.Expect('w8_r|text', 'An invalid length 8 was specified in stream function. 12 was expected.');
        Observer.Expect('w8_r|code', 'InvalidStreamLength');
        Observer.Expect('w8_rval', '0/Yes/1');
        Observer.Expect('w8_r2|text', 'An invalid length 8 was specified in stream function. 12 was expected.');
        Observer.Expect('w8_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_WriteReadLength_2()
    var
        Observer: Codeunit "Probe Observer";
        V: Decimal;
    begin
        V := -12.5;
        Do_Decimal(Observer, 'w16', V, 16, 16);
        V := -12.5;
        Do_Decimal(Observer, 'w0', V, 0, 0);
        V := -12.5;
        Do_Decimal(Observer, 'r8', V, -1, 8);
        Observer.Expect('w16_w|text', 'An invalid length 16 was specified in stream function. 12 was expected.');
        Observer.Expect('w16_w|code', 'InvalidStreamLength');
        Observer.Expect('w16_bytes', '0:');
        Observer.Expect('w16_r|text', 'An invalid length 16 was specified in stream function. 12 was expected.');
        Observer.Expect('w16_r|code', 'InvalidStreamLength');
        Observer.Expect('w16_rval', '0/Yes/1');
        Observer.Expect('w16_r2|text', 'An invalid length 16 was specified in stream function. 12 was expected.');
        Observer.Expect('w16_r2|code', 'InvalidStreamLength');
        Observer.Expect('w0_w|text', 'An invalid length 0 was specified in stream function. 12 was expected.');
        Observer.Expect('w0_w|code', 'InvalidStreamLength');
        Observer.Expect('w0_bytes', '0:');
        Observer.Expect('w0_r|text', 'An invalid length 0 was specified in stream function. 12 was expected.');
        Observer.Expect('w0_r|code', 'InvalidStreamLength');
        Observer.Expect('w0_rval', '0/Yes/1');
        Observer.Expect('w0_r2|text', 'An invalid length 0 was specified in stream function. 12 was expected.');
        Observer.Expect('w0_r2|code', 'InvalidStreamLength');
        Observer.Expect('r8_wret', '12');
        Observer.Expect('r8_bytes', '12:C10000000000000050120000');
        Observer.Expect('r8_r|text', 'An invalid length 8 was specified in stream function. 12 was expected.');
        Observer.Expect('r8_r|code', 'InvalidStreamLength');
        Observer.Expect('r8_rval', '0/No/1');
        Observer.Expect('r8_r2|text', 'An invalid length 8 was specified in stream function. 12 was expected.');
        Observer.Expect('r8_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Decimal_WriteReadLength_3()
    var
        Observer: Codeunit "Probe Observer";
        V: Decimal;
    begin
        V := -12.5;
        Do_Decimal(Observer, 'r0', V, -1, 0);
        Observer.Expect('r0_wret', '12');
        Observer.Expect('r0_bytes', '12:C10000000000000050120000');
        Observer.Expect('r0_r|text', 'An invalid length 0 was specified in stream function. 12 was expected.');
        Observer.Expect('r0_r|code', 'InvalidStreamLength');
        Observer.Expect('r0_rval', '0/No/1');
        Observer.Expect('r0_r2|text', 'An invalid length 0 was specified in stream function. 12 was expected.');
        Observer.Expect('r0_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_WriteReadLength_1()
    var
        Observer: Codeunit "Probe Observer";
        V: Guid;
    begin
        Evaluate(V, '{12345678-1234-1234-1234-123456789ABC}');
        Do_Guid(Observer, 'nguid', V, -1, -1);
        Evaluate(V, '{12345678-1234-1234-1234-123456789ABC}');
        Do_Guid(Observer, 'w16', V, 16, 16);
        Evaluate(V, '{12345678-1234-1234-1234-123456789ABC}');
        Do_Guid(Observer, 'w8', V, 8, 8);
        Observer.Expect('nguid_wret', '16');
        Observer.Expect('nguid_bytes', '16:78563412341234121234123456789ABC');
        Observer.Expect('nguid_rd', '16/{12345678-1234-1234-1234-123456789ABC}/Yes/17');
        Observer.Expect('nguid_rd2', '0/{00000000-0000-0000-0000-000000000000}/Yes/17');
        Observer.Expect('w16_wret', '16');
        Observer.Expect('w16_bytes', '16:78563412341234121234123456789ABC');
        Observer.Expect('w16_rd', '16/{12345678-1234-1234-1234-123456789ABC}/Yes/17');
        Observer.Expect('w16_rd2', '0/{00000000-0000-0000-0000-000000000000}/Yes/17');
        Observer.Expect('w8_w|text', 'An invalid length 8 was specified in stream function. 16 was expected.');
        Observer.Expect('w8_w|code', 'InvalidStreamLength');
        Observer.Expect('w8_bytes', '0:');
        Observer.Expect('w8_r|text', 'An invalid length 8 was specified in stream function. 16 was expected.');
        Observer.Expect('w8_r|code', 'InvalidStreamLength');
        Observer.Expect('w8_rval', '{00000000-0000-0000-0000-000000000000}/Yes/1');
        Observer.Expect('w8_r2|text', 'An invalid length 8 was specified in stream function. 16 was expected.');
        Observer.Expect('w8_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Guid_WriteReadLength_2()
    var
        Observer: Codeunit "Probe Observer";
        V: Guid;
    begin
        Evaluate(V, '{12345678-1234-1234-1234-123456789ABC}');
        Do_Guid(Observer, 'w0', V, 0, 0);
        Evaluate(V, '{12345678-1234-1234-1234-123456789ABC}');
        Do_Guid(Observer, 'r4', V, -1, 4);
        Evaluate(V, '{12345678-1234-1234-1234-123456789ABC}');
        Do_Guid(Observer, 'r0', V, -1, 0);
        Observer.Expect('w0_w|text', 'An invalid length 0 was specified in stream function. 16 was expected.');
        Observer.Expect('w0_w|code', 'InvalidStreamLength');
        Observer.Expect('w0_bytes', '0:');
        Observer.Expect('w0_r|text', 'An invalid length 0 was specified in stream function. 16 was expected.');
        Observer.Expect('w0_r|code', 'InvalidStreamLength');
        Observer.Expect('w0_rval', '{00000000-0000-0000-0000-000000000000}/Yes/1');
        Observer.Expect('w0_r2|text', 'An invalid length 0 was specified in stream function. 16 was expected.');
        Observer.Expect('w0_r2|code', 'InvalidStreamLength');
        Observer.Expect('r4_wret', '16');
        Observer.Expect('r4_bytes', '16:78563412341234121234123456789ABC');
        Observer.Expect('r4_r|text', 'An invalid length 4 was specified in stream function. 16 was expected.');
        Observer.Expect('r4_r|code', 'InvalidStreamLength');
        Observer.Expect('r4_rval', '{00000000-0000-0000-0000-000000000000}/No/1');
        Observer.Expect('r4_r2|text', 'An invalid length 4 was specified in stream function. 16 was expected.');
        Observer.Expect('r4_r2|code', 'InvalidStreamLength');
        Observer.Expect('r0_wret', '16');
        Observer.Expect('r0_bytes', '16:78563412341234121234123456789ABC');
        Observer.Expect('r0_r|text', 'An invalid length 0 was specified in stream function. 16 was expected.');
        Observer.Expect('r0_r|code', 'InvalidStreamLength');
        Observer.Expect('r0_rval', '{00000000-0000-0000-0000-000000000000}/No/1');
        Observer.Expect('r0_r2|text', 'An invalid length 0 was specified in stream function. 16 was expected.');
        Observer.Expect('r0_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Option_WriteReadLength_1()
    var
        Observer: Codeunit "Probe Observer";
        V: Option A,B,C;
    begin
        V := V::B;
        Do_Option(Observer, 'nb', V, -1, -1);
        V := V::B;
        Do_Option(Observer, 'w4', V, 4, 4);
        V := V::B;
        Do_Option(Observer, 'w1', V, 1, 1);
        Observer.Expect('nb_wret', '4');
        Observer.Expect('nb_bytes', '4:01000000');
        Observer.Expect('nb_rd', '4/B/Yes/5');
        Observer.Expect('nb_rd2', '0/A/Yes/5');
        Observer.Expect('w4_wret', '4');
        Observer.Expect('w4_bytes', '4:01000000');
        Observer.Expect('w4_rd', '4/B/Yes/5');
        Observer.Expect('w4_rd2', '0/A/Yes/5');
        Observer.Expect('w1_w|text', 'An invalid length 1 was specified in stream function. 4 was expected.');
        Observer.Expect('w1_w|code', 'InvalidStreamLength');
        Observer.Expect('w1_bytes', '0:');
        Observer.Expect('w1_r|text', 'An invalid length 1 was specified in stream function. 4 was expected.');
        Observer.Expect('w1_r|code', 'InvalidStreamLength');
        Observer.Expect('w1_rval', 'A/Yes/1');
        Observer.Expect('w1_r2|text', 'An invalid length 1 was specified in stream function. 4 was expected.');
        Observer.Expect('w1_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Option_WriteReadLength_2()
    var
        Observer: Codeunit "Probe Observer";
        V: Option A,B,C;
    begin
        V := V::B;
        Do_Option(Observer, 'w2', V, 2, 2);
        V := V::B;
        Do_Option(Observer, 'w0', V, 0, 0);
        V := V::B;
        Do_Option(Observer, 'r1', V, -1, 1);
        Observer.Expect('w2_w|text', 'An invalid length 2 was specified in stream function. 4 was expected.');
        Observer.Expect('w2_w|code', 'InvalidStreamLength');
        Observer.Expect('w2_bytes', '0:');
        Observer.Expect('w2_r|text', 'An invalid length 2 was specified in stream function. 4 was expected.');
        Observer.Expect('w2_r|code', 'InvalidStreamLength');
        Observer.Expect('w2_rval', 'A/Yes/1');
        Observer.Expect('w2_r2|text', 'An invalid length 2 was specified in stream function. 4 was expected.');
        Observer.Expect('w2_r2|code', 'InvalidStreamLength');
        Observer.Expect('w0_w|text', 'An invalid length 0 was specified in stream function. 4 was expected.');
        Observer.Expect('w0_w|code', 'InvalidStreamLength');
        Observer.Expect('w0_bytes', '0:');
        Observer.Expect('w0_r|text', 'An invalid length 0 was specified in stream function. 4 was expected.');
        Observer.Expect('w0_r|code', 'InvalidStreamLength');
        Observer.Expect('w0_rval', 'A/Yes/1');
        Observer.Expect('w0_r2|text', 'An invalid length 0 was specified in stream function. 4 was expected.');
        Observer.Expect('w0_r2|code', 'InvalidStreamLength');
        Observer.Expect('r1_wret', '4');
        Observer.Expect('r1_bytes', '4:01000000');
        Observer.Expect('r1_r|text', 'An invalid length 1 was specified in stream function. 4 was expected.');
        Observer.Expect('r1_r|code', 'InvalidStreamLength');
        Observer.Expect('r1_rval', 'A/No/1');
        Observer.Expect('r1_r2|text', 'An invalid length 1 was specified in stream function. 4 was expected.');
        Observer.Expect('r1_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Option_WriteReadLength_3()
    var
        Observer: Codeunit "Probe Observer";
        V: Option A,B,C;
    begin
        V := V::B;
        Do_Option(Observer, 'r0', V, -1, 0);
        Observer.Expect('r0_wret', '4');
        Observer.Expect('r0_bytes', '4:01000000');
        Observer.Expect('r0_r|text', 'An invalid length 0 was specified in stream function. 4 was expected.');
        Observer.Expect('r0_r|code', 'InvalidStreamLength');
        Observer.Expect('r0_rval', 'A/No/1');
        Observer.Expect('r0_r2|text', 'An invalid length 0 was specified in stream function. 4 was expected.');
        Observer.Expect('r0_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure W_Record(var O: OutStream; var Rr: Record "LT PnE Stream Rec"; WL: Integer; var Ret: Integer)
    begin
        if WL < 0 then
            Ret := O.Write(Rr)
        else
            Ret := O.Write(Rr, WL);
    end;

    [TryFunction]
    local procedure W_RecordId(var O: OutStream; Id: RecordId; WL: Integer; var Ret: Integer)
    begin
        if WL < 0 then
            Ret := O.Write(Id)
        else
            Ret := O.Write(Id, WL);
    end;

    local procedure Do_RecordKinds(var Observer: Codeunit "Probe Observer"; WL: Integer)
    var
        Helper: Codeunit "LT OutIn Helper";
        Rec: Record "LT PnE Stream Rec";
        Out: OutStream;
        Ret: Integer;
        Id: Text;
    begin
        Id := 'l' + Format(WL);
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        if W_Record(Out, Rec, WL, Ret) then
            Observer.Observe(Id + '_rec', Format(Ret))
        else
            Observer.ObserveError(Id + '_rec');
        Rec.Modify();
        Observer.Observe(Id + '_rec_bytes', Helper.Dump(Rec));
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        if W_RecordId(Out, Rec.RecordId(), WL, Ret) then
            Observer.Observe(Id + '_rid', Format(Ret))
        else
            Observer.ObserveError(Id + '_rid');
        Rec.Modify();
        Observer.Observe(Id + '_rid_bytes', Helper.Dump(Rec));
    end;

    [Test]
    procedure Record_RecordId_WriteLength()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Do_RecordKinds(Observer, -1);
        Do_RecordKinds(Observer, 0);
        Do_RecordKinds(Observer, 4);
        Do_RecordKinds(Observer, 16);
        Observer.Expect('l-1_rec|text', 'ALStream.ALWrite, invalid stream mode: Stream');
        Observer.Expect('l-1_rec|code', 'InvalidStreamMode');
        Observer.Expect('l-1_rec_bytes', '0:');
        Observer.Expect('l-1_rid|text', 'ALStream.ALWrite, invalid stream mode: Stream');
        Observer.Expect('l-1_rid|code', 'InvalidStreamMode');
        Observer.Expect('l-1_rid_bytes', '0:');
        Observer.Expect('l0_rec|text', 'ALStream.ALWrite, invalid stream mode: Stream');
        Observer.Expect('l0_rec|code', 'InvalidStreamMode');
        Observer.Expect('l0_rec_bytes', '0:');
        Observer.Expect('l0_rid|text', 'ALStream.ALWrite, invalid stream mode: Stream');
        Observer.Expect('l0_rid|code', 'InvalidStreamMode');
        Observer.Expect('l0_rid_bytes', '0:');
        Observer.Expect('l4_rec|text', 'ALStream.ALWrite, invalid stream mode: Stream');
        Observer.Expect('l4_rec|code', 'InvalidStreamMode');
        Observer.Expect('l4_rec_bytes', '0:');
        Observer.Expect('l4_rid|text', 'ALStream.ALWrite, invalid stream mode: Stream');
        Observer.Expect('l4_rid|code', 'InvalidStreamMode');
        Observer.Expect('l4_rid_bytes', '0:');
        Observer.Expect('l16_rec|text', 'ALStream.ALWrite, invalid stream mode: Stream');
        Observer.Expect('l16_rec|code', 'InvalidStreamMode');
        Observer.Expect('l16_rec_bytes', '0:');
        Observer.Expect('l16_rid|text', 'ALStream.ALWrite, invalid stream mode: Stream');
        Observer.Expect('l16_rid|code', 'InvalidStreamMode');
        Observer.Expect('l16_rid_bytes', '0:');
        Observer.Verify();
    end;

    // Char above 127 written with a length (al-runner issue 7387: a bitmap written byte by byte; the Char reaches OutStream.Write as a local and as a
    // parameter), and Write(Text, Length) of non-ASCII text. Char 65 is pinned above, Write(Char) without a length for 128..255 in
    // types/text-code-char/ByteCharHigh.al.
    [TryFunction]
    local procedure W_Text(var O: OutStream; V: Text; WL: Integer; var Ret: Integer)
    begin
        Ret := O.Write(V, WL);
    end;

    local procedure Do_Text(var Observer: Codeunit "Probe Observer"; Id: Text; V: Text; WL: Integer)
    var
        Helper: Codeunit "LT OutIn Helper";
        Rec: Record "LT PnE Stream Rec";
        Out: OutStream;
        Ret: Integer;
    begin
        Helper.Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        if W_Text(Out, V, WL, Ret) then
            Observer.Observe(Id + '_wret', Format(Ret))
        else
            Observer.ObserveError(Id + '_w');
        Rec.Modify();
        Observer.Observe(Id + '_bytes', Helper.Dump(Rec));
    end;

    local procedure Do_CharParam(var Observer: Codeunit "Probe Observer"; Id: Text; CharCode: Integer; WL: Integer)
    var
        C: Char;
    begin
        C := CharCode;
        Do_Char(Observer, Id, C, WL, WL);
    end;

    [Test]
    procedure Char_WriteReadLength_High_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Do_CharParam(Observer, 'c182_w1', 182, 1);
        Do_CharParam(Observer, 'c182_n', 182, -1);
        Do_CharParam(Observer, 'c128_w1', 128, 1);
        Do_CharParam(Observer, 'c255_w1', 255, 1);
        Observer.Expect('c182_w1_wret', '1');
        Observer.Expect('c182_w1_bytes', '1:14');
        Observer.Expect('c182_w1_rd', '1/¶/Yes/2');
        Observer.Expect('c182_w1_rd2', '0/\u0000/Yes/2');
        Observer.Expect('c182_n_wret', '1');
        Observer.Expect('c182_n_bytes', '1:14');
        Observer.Expect('c182_n_rd', '1/¶/Yes/2');
        Observer.Expect('c182_n_rd2', '0/\u0000/Yes/2');
        Observer.Expect('c128_w1_wret', '1');
        Observer.Expect('c128_w1_bytes', '1:3F');
        Observer.Expect('c128_w1_rd', '1/?/Yes/2');
        Observer.Expect('c128_w1_rd2', '0/\u0000/Yes/2');
        Observer.Expect('c255_w1_wret', '1');
        Observer.Expect('c255_w1_bytes', '1:98');
        Observer.Expect('c255_w1_rd', '1/ÿ/Yes/2');
        Observer.Expect('c255_w1_rd2', '0/\u0000/Yes/2');
        Observer.Verify();
    end;

    [Test]
    procedure Char_WriteReadLength_High_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Do_CharParam(Observer, 'c127_w1', 127, 1);
        Do_CharParam(Observer, 'c256_w1', 256, 1);
        Do_CharParam(Observer, 'c8364_w1', 8364, 1);
        Do_CharParam(Observer, 'c182_w2', 182, 2);
        Observer.Expect('c127_w1_wret', '1');
        Observer.Expect('c127_w1_bytes', '1:7F');
        Observer.Expect('c127_w1_rd', '1//Yes/2');
        Observer.Expect('c127_w1_rd2', '0/\u0000/Yes/2');
        Observer.Expect('c256_w1_wret', '1');
        Observer.Expect('c256_w1_bytes', '1:41');
        Observer.Expect('c256_w1_rd', '1/A/Yes/2');
        Observer.Expect('c256_w1_rd2', '0/\u0000/Yes/2');
        Observer.Expect('c8364_w1_wret', '1');
        Observer.Expect('c8364_w1_bytes', '1:B1');
        Observer.Expect('c8364_w1_rd', '1/€/Yes/2');
        Observer.Expect('c8364_w1_rd2', '0/\u0000/Yes/2');
        Observer.Expect('c182_w2_w|text', 'An invalid length 2 was specified in stream function. 1 was expected.');
        Observer.Expect('c182_w2_w|code', 'InvalidStreamLength');
        Observer.Expect('c182_w2_bytes', '0:');
        Observer.Expect('c182_w2_r|text', 'An invalid length 2 was specified in stream function. 1 was expected.');
        Observer.Expect('c182_w2_r|code', 'InvalidStreamLength');
        Observer.Expect('c182_w2_rval', '\u0000/Yes/1');
        Observer.Expect('c182_w2_r2|text', 'An invalid length 2 was specified in stream function. 1 was expected.');
        Observer.Expect('c182_w2_r2|code', 'InvalidStreamLength');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WriteLength_NonAscii()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        T := 'A';
        Do_Text(Observer, 't_a_1', T, 1);
        Do_Text(Observer, 't_pilcrow_1', CopyStr('¶', 1, 1), 1);
        Do_Text(Observer, 't_pilcrow_2', CopyStr('¶', 1, 1), 2);
        Do_Text(Observer, 't_eacute_1', CopyStr('é', 1, 1), 1);
        Do_Text(Observer, 't_euro_1', CopyStr('€', 1, 1), 1);
        Do_Text(Observer, 't_ab_pilcrow_3', 'a¶b', 3);
        Do_Text(Observer, 't_ab_pilcrow_4', 'a¶b', 4);
        Do_Text(Observer, 't_ab_2', 'ab', 2);
        Observer.Expect('t_a_1_wret', '2');
        Observer.Expect('t_a_1_bytes', '2:4100');
        Observer.Expect('t_pilcrow_1_wret', '2');
        Observer.Expect('t_pilcrow_1_bytes', '2:1400');
        Observer.Expect('t_pilcrow_2_wret', '2');
        Observer.Expect('t_pilcrow_2_bytes', '2:1400');
        Observer.Expect('t_eacute_1_wret', '2');
        Observer.Expect('t_eacute_1_bytes', '2:8200');
        Observer.Expect('t_euro_1_wret', '2');
        Observer.Expect('t_euro_1_bytes', '2:B100');
        Observer.Expect('t_ab_pilcrow_3_wret', '4');
        Observer.Expect('t_ab_pilcrow_3_bytes', '4:61146200');
        Observer.Expect('t_ab_pilcrow_4_wret', '4');
        Observer.Expect('t_ab_pilcrow_4_bytes', '4:61146200');
        Observer.Expect('t_ab_2_wret', '3');
        Observer.Expect('t_ab_2_bytes', '3:616200');
        Observer.Verify();
    end;
}
