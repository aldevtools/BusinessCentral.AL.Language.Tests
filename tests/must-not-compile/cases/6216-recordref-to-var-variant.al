// @expect AL0133 | Argument 1: cannot convert from 'RecordRef' to 'var Variant'
// @expect AL0133 | Argument 1: cannot convert from 'RecordRef' to 'var Variant'
// @expect AL0133 | Argument 1: cannot convert from 'RecordRef' to 'var Variant'
// @expect AL0133 | Argument 1: cannot convert from 'RecordRef' to 'var Variant'
// @expect AL0133 | Argument 1: cannot convert from 'RecordRef' to 'var Variant'
// @expect AL0133 | Argument 1: cannot convert from 'RecordRef' to 'var Variant'
// A RecordRef (local variable, parameter, var parameter, global, array element; also through an interface) cannot be passed to a var Variant parameter, as a Record cannot (case 1784).
// Assign it to a Variant variable first. A by-value Variant parameter takes it (codeunit 73482, Card_NotOpen_PassedByValue).
// (al-runner issue 10647)
codeunit 56216 "MNC C6216"
{
    var
        GlobalRef: RecordRef;

    procedure Probe(Param: RecordRef; var VarParam: RecordRef)
    var
        LocalRef: RecordRef;
        Refs: array[2] of RecordRef;
        Taker: Interface "MNC I6216";
    begin
        Take(LocalRef);
        Take(Param);
        Take(VarParam);
        Take(GlobalRef);
        Take(Refs[1]);
        Taker.Take(LocalRef);
    end;

    procedure Take(var V: Variant)
    begin
    end;
}

interface "MNC I6216"
{
    procedure Take(var V: Variant)
}
