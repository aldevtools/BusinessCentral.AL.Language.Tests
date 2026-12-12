// @expect AL0192 | The return value must be used for the method 'FieldCount'
// @expect AL0192 | The return value must be used for the method 'FieldCount'
// @expect AL0192 | The return value must be used for the method 'FieldCount'
// @expect AL0192 | The return value must be used for the method 'FieldCount'
// KeyRef.FieldCount as a plain statement does not compile on a KeyRef parameter, without parentheses and under asserterror
// (a local KeyRef with parentheses: case 3877). Assigned it compiles.
// The AL compiler 30.0.43 gives these diagnostics, and no other, on the System symbols of BC 27.5, 28.5 and 29.0.
codeunit 58320 "MNC 5406 FieldCount Shapes"
{
    procedure Param(K: KeyRef)
    begin
        K.FieldCount();
    end;

    procedure VarParam(var K: KeyRef)
    begin
        K.FieldCount();
    end;

    procedure WithoutParentheses()
    var
        K: KeyRef;
    begin
        K.FieldCount;
    end;

    procedure UnderAsserterror()
    var
        K: KeyRef;
    begin
        asserterror K.FieldCount();
    end;

    procedure Used()
    var
        K: KeyRef;
        N: Integer;
    begin
        N := K.FieldCount();
    end;
}
