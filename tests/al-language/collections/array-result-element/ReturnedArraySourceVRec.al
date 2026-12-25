// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67318 "COL RAX T VRec 1"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure VRec_RunSource()
    var
        VA: array[2] of Variant; VB: array[2] of Variant; Rec: Record "COL RAX Rec"; Tmp: Record "COL RAX Rec" temporary; RA: RecordRef; RB: RecordRef;
    begin
        S := '';
        Rec.Name := 'r'; VA[1] := Rec; CopyArray(VB, VA, 1); Codeunit.Run(Codeunit::"COL RAX RecRun", VA[1]); Rd(NameOf(VA[1])); Rd(NameOf(VB[1])); Rd(Rec.Name);
        Want('run/r/r/');
    end;

    [Test]
    procedure VRec_RunCopy()
    var
        VA: array[2] of Variant; VB: array[2] of Variant; Rec: Record "COL RAX Rec"; Tmp: Record "COL RAX Rec" temporary; RA: RecordRef; RB: RecordRef;
    begin
        S := '';
        Rec.Name := 'r'; VA[1] := Rec; CopyArray(VB, VA, 1); Codeunit.Run(Codeunit::"COL RAX RecRun", VB[1]); Rd(NameOf(VA[1])); Rd(NameOf(VB[1])); Rd(Rec.Name);
        Want('r/run/r/');
    end;

    [Test]
    procedure VRec_Assign()
    var
        VA: array[2] of Variant; VB: array[2] of Variant; Rec: Record "COL RAX Rec"; Tmp: Record "COL RAX Rec" temporary; RA: RecordRef; RB: RecordRef;
    begin
        S := '';
        Rec.Name := 'r'; VA[1] := Rec; VB[1] := VA[1]; Codeunit.Run(Codeunit::"COL RAX RecRun", VA[1]); Rd(NameOf(VA[1])); Rd(NameOf(VB[1]));
        Want('run/r/');
    end;

    [Test]
    procedure VRec_Ref()
    var
        VA: array[2] of Variant; VB: array[2] of Variant; Rec: Record "COL RAX Rec"; Tmp: Record "COL RAX Rec" temporary; RA: RecordRef; RB: RecordRef;
    begin
        S := '';
        Rec.Name := 'r'; VA[1] := Rec; CopyArray(VB, VA, 1); RA.GetTable(VA[1]); RA.Field(2).Value := 'z'; Rd(NameOf(VA[1])); Rd(NameOf(VB[1]));
        Want('r/r/');
    end;

    [Test]
    procedure VRec_Filter()
    var
        VA: array[2] of Variant; VB: array[2] of Variant; Rec: Record "COL RAX Rec"; Tmp: Record "COL RAX Rec" temporary; RA: RecordRef; RB: RecordRef;
    begin
        S := '';
        Rec.Name := 'r'; Rec.SetRange(Name, 'r'); VA[1] := Rec; CopyArray(VB, VA, 1); RA.GetTable(VA[1]); RB.GetTable(VB[1]); Rd(RA.GetFilters()); Rd(RB.GetFilters());
        Want('Name: r/Name: r/');
    end;

    [Test]
    procedure VRec_TmpRows()
    var
        VA: array[2] of Variant; VB: array[2] of Variant; Rec: Record "COL RAX Rec"; Tmp: Record "COL RAX Rec" temporary; RA: RecordRef; RB: RecordRef;
    begin
        S := '';
        Tmp."No." := '1'; Tmp.Insert(); VA[1] := Tmp; CopyArray(VB, VA, 1); RA.GetTable(VA[1]); RB.GetTable(VB[1]); Rd(Format(RA.Count())); Rd(Format(RB.Count())); RA.Field(1).Value := '2'; RA.Insert(); Rd(Format(RA.Count())); Rd(Format(RB.Count())); Rd(Format(Tmp.Count()));
        Want('0/0/1/0/1/');
    end;

    local procedure Want(BC: Text)
    var
        Assert: Codeunit Assert;
    begin
        Assert.AreEqual(BC, S, 'what BC gives');
    end;

    local procedure Rd(T: Text)
    begin
        S += T + '/';
    end;

    local procedure Ask()
    var
        Pub: Codeunit "COL RAX Pub";
    begin
        S += '<' + Pub.Ask() + '>/';
    end;

    local procedure Kind(V: Variant): Text
    begin
        case true of
            V.IsInteger():
                exit('Integer:' + Format(V));
            V.IsRecord():
                exit('Record:' + NameOf(V));
            V.IsCodeunit():
                exit('Codeunit');
            Format(V) = '':
                exit('empty');
        end;
        exit('other:' + Format(V));
    end;

    local procedure NameOf(V: Variant): Text
    var
        Rec: Record "COL RAX Rec";
    begin
        Rec := V;
        exit(Rec.Name);
    end;

    local procedure ClearVarParam(var A: array[3] of Variant)
    begin
        Clear(A);
    end;

    local procedure ClearByValue(A: array[3] of Variant)
    begin
        Clear(A);
    end;
}
