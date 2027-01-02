// A variable with the name of an enum, or of the first namespace part, wins over the enum.
// @expect AL0132 | 'Integer' does not contain a definition for 'FromInteger'
// @expect AL0151 | Expression must be an Option type. Use '::' to access option members (e.g., MyOption::Value).
// @expect AL0311 | Member 'FromInteger(Integer)' cannot be accessed with an instance reference; qualify it with 'EnumType' instead
// @expect AL0132 | 'Integer' does not contain a definition for 'Kinds'
namespace Alpha.Kinds;

enum 50000 MNCKind
{
    value(0; Zero) { }
}

codeunit 50001 "MNC NQ Shadowed Names"
{
    procedure VariableNamedLikeTheEnum()
    var
        MNCKind: Integer;
        T: Text;
    begin
        T := Format(MNCKind.FromInteger(0));
    end;

    procedure OptionAccessOnVariableNamedLikeTheEnum()
    var
        MNCKind: Integer;
        T: Text;
    begin
        T := Format(MNCKind::Zero);
    end;

    procedure EnumVariableNamedLikeTheEnum()
    var
        MNCKind: Enum MNCKind;
        T: Text;
    begin
        T := Format(MNCKind.FromInteger(0));
    end;

    procedure VariableNamedLikeTheFirstPart()
    var
        Alpha: Integer;
        T: Text;
    begin
        T := Format(Alpha.Kinds.MNCKind.FromInteger(0));
    end;
}
