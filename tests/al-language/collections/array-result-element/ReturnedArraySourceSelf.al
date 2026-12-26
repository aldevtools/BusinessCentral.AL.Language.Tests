// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/array/array-copyarray-method
// Scope: in-scope
// Fixtures used: own objects "COL RAX ..."
// local object: the cells need globals of the owning codeunit, routes that return them and record arrays of an own table.
// Probe: written for aldevtools/BusinessCentral.AL.Runner#10642. Who keeps an element of an array that a procedure returned:
//   what the source of the array is, how the element is read, copied, cleared and passed on.
// BC versions: 27.5, 28.5, 29.0
// Result: measured on BC 28.5 with a standalone app; the pull request CI run confirms the other versions.

codeunit 67090 "COL RAX T Self 1"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure SelfTmp_Row()
    var
        G: array[2, 3] of Record "COL RAX Rec" temporary; A: array[3] of Record "COL RAX Rec" temporary; I: Integer;
    begin
        S := '';
        G[1, 1].Name := 'a'; G[1, 2].Name := 'b'; G[1, 3].Name := 'd'; G[1, 2].SetRange(Name, 'b'); G[1, 2]."No." := '1'; G[1, 2].Insert(); CopyArray(G[1], G[1], 1); Rd(G[1, 1].Name + ':' + G[1, 1].GetFilters()); Rd(G[1, 2].Name + ':' + G[1, 2].GetFilters()); Rd(G[1, 3].Name + ':' + G[1, 3].GetFilters()); Rd(Format(G[1, 1].Count()) + Format(G[1, 2].Count()));
        Want('a:/b:Name: b/d:/11/');
    end;

    [Test]
    procedure SelfTmp_Row_Shift()
    var
        G: array[2, 3] of Record "COL RAX Rec" temporary; A: array[3] of Record "COL RAX Rec" temporary; I: Integer;
    begin
        S := '';
        G[1, 1].Name := 'a'; G[1, 2].Name := 'b'; G[1, 3].Name := 'd'; G[1, 2].SetRange(Name, 'b'); G[1, 2]."No." := '1'; G[1, 2].Insert(); asserterror CopyArray(G[1], G[1], 2, 2); Rd(GetLastErrorText());
        Want('CopyArray: The length parameter 2 does not match the length of the destination array 3./');
    end;

    [Test]
    procedure SelfTmp_Row_Part()
    var
        G: array[2, 3] of Record "COL RAX Rec" temporary; A: array[3] of Record "COL RAX Rec" temporary; I: Integer;
    begin
        S := '';
        G[1, 1].Name := 'a'; G[1, 2].Name := 'b'; G[1, 3].Name := 'd'; G[1, 2].SetRange(Name, 'b'); G[1, 2]."No." := '1'; G[1, 2].Insert(); asserterror CopyArray(G[1], G[1], 1, 2); Rd(GetLastErrorText());
        Want('CopyArray: The length parameter 2 does not match the length of the destination array 3./');
    end;

    [Test]
    procedure SelfTmp_Row_After()
    var
        G: array[2, 3] of Record "COL RAX Rec" temporary; A: array[3] of Record "COL RAX Rec" temporary; I: Integer;
    begin
        S := '';
        G[1, 1].Name := 'a'; G[1, 2].Name := 'b'; G[1, 3].Name := 'd'; G[1, 2].SetRange(Name, 'b'); G[1, 2]."No." := '1'; G[1, 2].Insert(); CopyArray(G[1], G[1], 1); G[1, 1].Name := 'z'; Rd(G[1, 1].Name + ':' + G[1, 1].GetFilters()); Rd(G[1, 2].Name + ':' + G[1, 2].GetFilters()); Rd(G[1, 3].Name + ':' + G[1, 3].GetFilters()); Rd(Format(G[1, 1].Count()) + Format(G[1, 2].Count()));
        Want('z:/b:Name: b/d:/11/');
    end;

    [Test]
    procedure SelfCu_Row()
    var
        G: array[2, 3] of Codeunit "COL RAX Box"; V: array[3] of Variant; Rec: Record "COL RAX Rec";
    begin
        S := '';
        G[1, 1].SetVal('a'); G[1, 2].SetVal('b'); CopyArray(G[1], G[1], 1); Rd(G[1, 1].GetVal()); Rd(G[1, 2].GetVal());
        Want('a/b/');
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

codeunit 67097 "COL RAX T Self 1 R"
{
    Subtype = Test;

    var
        S: Text;

    [Test]
    procedure SelfRec_Row()
    var
        G: array[2, 3] of Record "COL RAX Rec"; A: array[3] of Record "COL RAX Rec"; I: Integer;
    begin
        S := '';
        G[1, 1].Name := 'a'; G[1, 2].Name := 'b'; G[1, 3].Name := 'd'; G[1, 2].SetRange(Name, 'b'); CopyArray(G[1], G[1], 1); Rd(G[1, 1].Name + ':' + G[1, 1].GetFilters()); Rd(G[1, 2].Name + ':' + G[1, 2].GetFilters()); Rd(G[1, 3].Name + ':' + G[1, 3].GetFilters());
        Want('a:/b:Name: b/d:/');
    end;

    [Test]
    procedure SelfRec_Row_Shift()
    var
        G: array[2, 3] of Record "COL RAX Rec"; A: array[3] of Record "COL RAX Rec"; I: Integer;
    begin
        S := '';
        G[1, 1].Name := 'a'; G[1, 2].Name := 'b'; G[1, 3].Name := 'd'; G[1, 2].SetRange(Name, 'b'); asserterror CopyArray(G[1], G[1], 2, 2); Rd(GetLastErrorText());
        Want('CopyArray: The length parameter 2 does not match the length of the destination array 3./');
    end;

    [Test]
    procedure SelfRec_Row_Part()
    var
        G: array[2, 3] of Record "COL RAX Rec"; A: array[3] of Record "COL RAX Rec"; I: Integer;
    begin
        S := '';
        G[1, 1].Name := 'a'; G[1, 2].Name := 'b'; G[1, 3].Name := 'd'; G[1, 2].SetRange(Name, 'b'); asserterror CopyArray(G[1], G[1], 1, 2); Rd(GetLastErrorText());
        Want('CopyArray: The length parameter 2 does not match the length of the destination array 3./');
    end;

    [Test]
    procedure SelfRec_Row_After()
    var
        G: array[2, 3] of Record "COL RAX Rec"; A: array[3] of Record "COL RAX Rec"; I: Integer;
    begin
        S := '';
        G[1, 1].Name := 'a'; G[1, 2].Name := 'b'; G[1, 3].Name := 'd'; G[1, 2].SetRange(Name, 'b'); CopyArray(G[1], G[1], 1); G[1, 1].Name := 'z'; Rd(G[1, 1].Name + ':' + G[1, 1].GetFilters()); Rd(G[1, 2].Name + ':' + G[1, 2].GetFilters()); Rd(G[1, 3].Name + ':' + G[1, 3].GetFilters());
        Want('z:/b:Name: b/d:/');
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
