// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84049, 84050, 84053, 84054, 84055 (OVSE *)
// local object: an event publisher and its subscribers are what is under test.
// Probe (al-runner issue 11444): what a var parameter keeps when its subscriber raises an error, per value type.
codeunit 84055 "OVSE Tests"
{
    Subtype = Test;

    var
        Pub: Codeunit "OVSE Pub";
        GT: Text;
        GI: Integer;

    [Test]
    procedure Scalars_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        C: Code[20];
        I: Integer;
        B: BigInteger;
        D: Decimal;
        Bo: Boolean;
    begin
        asserterror Pub.Scalars(T, C, I, B, D, Bo);
        Observer.Observe('cells', ' @@ text: ' + T + ' @@ code: ' + C + ' @@ integer: ' + Format(I, 0, 9) + ' @@ biginteger: ' + Format(B, 0, 9) + ' @@ decimal: ' + Format(D, 0, 9) + ' @@ boolean: ' + Format(Bo, 0, 9));
        Observer.Expect('cells', ' @@ text: new @@ code: NEW @@ integer: 2 @@ biginteger: 2 @@ decimal: 2.5 @@ boolean: true');
        Observer.Verify();
    end;

    [Test]
    procedure Scalars_Try()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        C: Code[20];
        I: Integer;
        B: BigInteger;
        D: Decimal;
        Bo: Boolean;
    begin
        if TryScalars(T, C, I, B, D, Bo) then
            Error('no error');
        Observer.Observe('cells', ' @@ text: ' + T + ' @@ code: ' + C + ' @@ integer: ' + Format(I, 0, 9) + ' @@ biginteger: ' + Format(B, 0, 9) + ' @@ decimal: ' + Format(D, 0, 9) + ' @@ boolean: ' + Format(Bo, 0, 9));
        Observer.Expect('cells', ' @@ text: new @@ code: NEW @@ integer: 2 @@ biginteger: 2 @@ decimal: 2.5 @@ boolean: true');
        Observer.Verify();
    end;

    [Test]
    procedure Others_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        Da: Date;
        Ti: Time;
        Dt: DateTime;
        Du: Duration;
        G: Guid;
        E: Enum "OVSE Color";
    begin
        asserterror Pub.Others(Da, Ti, Dt, Du, G, E);
        Observer.Observe('cells', ' @@ date: ' + Format(Da, 0, 9) + ' @@ time: ' + Format(Ti, 0, 9) + ' @@ datetime set: ' + Format(Dt <> 0DT, 0, 9) + ' @@ duration: ' + Format(Du, 0, 9) + ' @@ guid: ' + Format(G) + ' @@ enum: ' + Format(E));
        Observer.Expect('cells', ' @@ date: 2022-02-02 @@ time: 02:02:02 @@ datetime set: true @@ duration: P0DT0H0M2.0S @@ guid: {22222222-2222-2222-2222-222222222222} @@ enum: Blue');
        Observer.Verify();
    end;

    [Test]
    procedure Objects_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "OVSE Row";
        J: JsonObject;
        L: List of [Integer];
        V: Variant;
        JT: Text;
    begin
        V := 1;
        asserterror Pub.Objects(R, J, L, V);
        J.WriteTo(JT);
        Observer.Observe('cells', ' @@ record field: ' + R.Txt + ' @@ json: ' + JT + ' @@ list: ' + Format(L.Count(), 0, 9) + ' @@ variant: ' + Format(V));
        Observer.Expect('cells', ' @@ record field: new @@ json: {"new":1} @@ list: 1 @@ variant: 2');
        Observer.Verify();
    end;

    [Test]
    procedure Places_AssertError()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "OVSE Row";
        A: array[2] of Integer;
        C: Code[20];
        B: BigInteger;
        D: Decimal;
        Bo: Boolean;
        Log: Text;
    begin
        asserterror Pub.Scalars(GT, C, GI, B, D, Bo);
        Log := ' @@ global text: ' + GT + ' @@ global integer: ' + Format(GI, 0, 9);
        GT := '';
        asserterror Pub.Scalars(GT, C, R.Num, B, D, Bo);
        Log += ' @@ field integer: ' + Format(R.Num, 0, 9);
        asserterror Pub.Scalars(GT, C, A[1], B, D, Bo);
        Log += ' @@ element integer: ' + Format(A[1], 0, 9);
        Observer.Observe('cells', Log);
        Observer.Expect('cells', ' @@ global text: new @@ global integer: 2 @@ field integer: 2 @@ element integer: 2');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryScalars(var T: Text; var C: Code[20]; var I: Integer; var B: BigInteger; var D: Decimal; var Bo: Boolean)
    begin
        Pub.Scalars(T, C, I, B, D, Bo);
    end;
}
