// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer; "CLB Row" and "CLB Store" (ClearSharedCodeunitTempRef.al), "CLR Nested"
//   (ClearSharedCodeunitSetterOwner.al), "CLV Kind" (ClearSharedCodeunitStoreShapes.al).
// local object: the definition of the stores is under test (their globals and that they implement an interface), and so is
//   the kind of the owner that runs ClearAll (its Subtype, SingleInstance and TableNo).
// Area: ClearAll() in an owner whose global codeunit variable shares its instance with an interface. The stores have the
//   globals of "CLQ Store Plus", "CLQ Wrapper", "CLT B2 Store", "CLR Register" and "CLV Price Store", and each implements
//   an interface. ClearSharedCodeunitTwoHolders.al and ClearSharedCodeunitPlusUncalled.al measure these stores through
//   codeunit variables and a Variant only.
// Matrix: 5 stores x 5 owners (plain, SingleInstance, Subtype Normal, with a TableNo, test codeunit) x 4 states of the
//   instance before ClearAll (Uncalled: no call; Touched: a call that wrote nothing; Scalars: a call that wrote scalars
//   only; Rows: calls that wrote rows and scalars) x 13 holders. Each is the only holder besides the owner's variable: an interface
//   as local of the caller, by-value parameter, var parameter, global of another codeunit, element of a List and of a
//   Dictionary of [Integer, Interface] (each a local and a global); a codeunit global; an element of an array of
//   codeunits; a Variant; the owner's own second global; and no other holder at all.
//   One more test per owner: a codeunit variable holds the store inside the wrapper.
// Not here: a report as owner (it cannot implement the owner interface), a bound store, and a ClearAll that runs while a
//   routine of the store runs.
// BC versions: 27.5+

interface "COD ClearFace Store"
{
    procedure Touch();
    procedure SetScalars(V: Integer);
    procedure Write(V: Integer);
    procedure State(): Text;
}

interface "COD ClearFace Owner"
{
    procedure Fresh(S: Integer; var I: Interface "COD ClearFace Store");
    procedure FreshCodeunit(S: Integer; var Plus2: Codeunit "COD ClearFace Plus"; var Wrap2: Codeunit "COD ClearFace Wrap"; var TwoDim2: Codeunit "COD ClearFace TwoDim"; var Reg2: Codeunit "COD ClearFace Reg"; var Price2: Codeunit "COD ClearFace Price");
    procedure ClearAllGlobals();
    procedure WriteX(S: Integer; V: Integer);
    procedure StateX(S: Integer): Text;
    procedure ShareWithSecond(S: Integer);
    procedure Second(S: Integer): Interface "COD ClearFace Store";
}

codeunit 64285 "COD ClearFace Plus" implements "COD ClearFace Store"
{
    var
        Rows: Record "CLB Row" temporary;
        Refs: array[2, 3] of RecordRef;
        Ints: array[3] of Integer;
        N: Integer;

    procedure Touch()
    begin
    end;

    procedure SetScalars(V: Integer)
    begin
        Ints[1] := V;
        N := V;
    end;

    procedure Write(V: Integer)
    begin
        Rows.Init();
        Rows."No." := V;
        Rows.Insert();
        if Refs[1, 1].Number() = 0 then
            Refs[1, 1].Open(Database::"CLB Row", true);
        SetScalars(V);
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('rows=%1 ref11=%2 int1=%3 n=%4', Rows.Count(), Refs[1, 1].Number(), Ints[1], N));
    end;
}

codeunit 64286 "COD ClearFace Wrap" implements "COD ClearFace Store"
{
    var
        X: Codeunit "CLB Store";
        N: Integer;

    procedure Touch()
    begin
    end;

    procedure SetScalars(V: Integer)
    begin
        N := V;
    end;

    procedure Write(V: Integer)
    begin
        X.Write(V);
        SetScalars(V);
    end;

    procedure State(): Text
    begin
        exit(X.State() + ' n=' + Format(N));
    end;

    procedure Inner(var Y: Codeunit "CLB Store")
    begin
        Y := X;
    end;
}

codeunit 64287 "COD ClearFace TwoDim" implements "COD ClearFace Store"
{
    var
        Rows: array[2, 2] of Record "CLB Row" temporary;
        Ints: array[2] of Integer;

    procedure Touch()
    begin
    end;

    procedure SetScalars(V: Integer)
    begin
        Ints[1] := V;
    end;

    procedure Write(V: Integer)
    begin
        Rows[1, 2].Init();
        Rows[1, 2]."No." := V;
        Rows[1, 2].Insert();
        SetScalars(V);
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('rows=%1 int1=%2', Rows[1, 2].Count(), Ints[1]));
    end;
}

codeunit 64288 "COD ClearFace Reg" implements "COD ClearFace Store"
{
    TableNo = "CLB Row";

    var
        Rows: Record "CLB Row" temporary;
        Other: Record "CLB Row";
        Dec: Decimal;
        Flag: Boolean;
        Cd: Code[20];
        Nested: Codeunit "CLR Nested";

    procedure Touch()
    begin
    end;

    procedure SetScalars(V: Integer)
    begin
        Other.SetRange("No.", V);
        Dec := V + 0.5;
        Flag := true;
        Cd := 'MARK';
        Nested.Set(V);
    end;

    procedure Write(V: Integer)
    begin
        Rows.Init();
        Rows."No." := V;
        Rows.Insert();
        SetScalars(V);
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('rows=%1 filter=%2 dec=%3 flag=%4 code=%5 nested=%6',
            Rows.Count(), Other.GetFilters(), Format(Dec, 0, 9), Format(Flag, 0, 9), Cd, Nested.Get()));
    end;
}

codeunit 64289 "COD ClearFace Price" implements "COD ClearFace Store"
{
    var
        Rows: Record "CLB Row" temporary;
        Kind: Enum "CLV Kind";
        Int: Integer;
        LblC: Label 'store label', Comment = 'a comment';

    procedure Touch()
    begin
    end;

    procedure SetScalars(V: Integer)
    begin
        Kind := Kind::Beta;
        Int := V;
    end;

    procedure Write(V: Integer)
    begin
        Rows.Init();
        Rows."No." := V;
        Rows.Insert();
        SetScalars(V);
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('rows=%1 kind=%2 int=%3 label=%4', Rows.Count(), Kind.AsInteger(), Int, LblC));
    end;
}

codeunit 64290 "COD ClearFace Plain Owner" implements "COD ClearFace Owner"
{
    var
        Plus: Codeunit "COD ClearFace Plus";
        SecondPlus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        SecondWrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        SecondTwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        SecondReg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        SecondPrice: Codeunit "COD ClearFace Price";

    procedure Fresh(S: Integer; var I: Interface "COD ClearFace Store")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                I := Plus;
            2:
                I := Wrap;
            3:
                I := TwoDim;
            4:
                I := Reg;
            5:
                I := Price;
        end;
    end;

    procedure FreshCodeunit(S: Integer; var Plus2: Codeunit "COD ClearFace Plus"; var Wrap2: Codeunit "COD ClearFace Wrap"; var TwoDim2: Codeunit "COD ClearFace TwoDim"; var Reg2: Codeunit "COD ClearFace Reg"; var Price2: Codeunit "COD ClearFace Price")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                Plus2 := Plus;
            2:
                Wrap2 := Wrap;
            3:
                TwoDim2 := TwoDim;
            4:
                Reg2 := Reg;
            5:
                Price2 := Price;
        end;
    end;

    procedure ClearAllGlobals()
    begin
        ClearAll();
    end;

    procedure WriteX(S: Integer; V: Integer)
    begin
        case S of
            1:
                Plus.Write(V);
            2:
                Wrap.Write(V);
            3:
                TwoDim.Write(V);
            4:
                Reg.Write(V);
            5:
                Price.Write(V);
        end;
    end;

    procedure StateX(S: Integer): Text
    begin
        case S of
            1:
                exit(Plus.State());
            2:
                exit(Wrap.State());
            3:
                exit(TwoDim.State());
            4:
                exit(Reg.State());
            5:
                exit(Price.State());
        end;
    end;

    procedure ShareWithSecond(S: Integer)
    begin
        case S of
            1:
                SecondPlus := Plus;
            2:
                SecondWrap := Wrap;
            3:
                SecondTwoDim := TwoDim;
            4:
                SecondReg := Reg;
            5:
                SecondPrice := Price;
        end;
    end;

    procedure Second(S: Integer): Interface "COD ClearFace Store"
    begin
        case S of
            1:
                exit(SecondPlus);
            2:
                exit(SecondWrap);
            3:
                exit(SecondTwoDim);
            4:
                exit(SecondReg);
            5:
                exit(SecondPrice);
        end;
    end;
}

codeunit 64291 "COD ClearFace SI Owner" implements "COD ClearFace Owner"
{
    SingleInstance = true;

    var
        Plus: Codeunit "COD ClearFace Plus";
        SecondPlus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        SecondWrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        SecondTwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        SecondReg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        SecondPrice: Codeunit "COD ClearFace Price";

    procedure Fresh(S: Integer; var I: Interface "COD ClearFace Store")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                I := Plus;
            2:
                I := Wrap;
            3:
                I := TwoDim;
            4:
                I := Reg;
            5:
                I := Price;
        end;
    end;

    procedure FreshCodeunit(S: Integer; var Plus2: Codeunit "COD ClearFace Plus"; var Wrap2: Codeunit "COD ClearFace Wrap"; var TwoDim2: Codeunit "COD ClearFace TwoDim"; var Reg2: Codeunit "COD ClearFace Reg"; var Price2: Codeunit "COD ClearFace Price")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                Plus2 := Plus;
            2:
                Wrap2 := Wrap;
            3:
                TwoDim2 := TwoDim;
            4:
                Reg2 := Reg;
            5:
                Price2 := Price;
        end;
    end;

    procedure ClearAllGlobals()
    begin
        ClearAll();
    end;

    procedure WriteX(S: Integer; V: Integer)
    begin
        case S of
            1:
                Plus.Write(V);
            2:
                Wrap.Write(V);
            3:
                TwoDim.Write(V);
            4:
                Reg.Write(V);
            5:
                Price.Write(V);
        end;
    end;

    procedure StateX(S: Integer): Text
    begin
        case S of
            1:
                exit(Plus.State());
            2:
                exit(Wrap.State());
            3:
                exit(TwoDim.State());
            4:
                exit(Reg.State());
            5:
                exit(Price.State());
        end;
    end;

    procedure ShareWithSecond(S: Integer)
    begin
        case S of
            1:
                SecondPlus := Plus;
            2:
                SecondWrap := Wrap;
            3:
                SecondTwoDim := TwoDim;
            4:
                SecondReg := Reg;
            5:
                SecondPrice := Price;
        end;
    end;

    procedure Second(S: Integer): Interface "COD ClearFace Store"
    begin
        case S of
            1:
                exit(SecondPlus);
            2:
                exit(SecondWrap);
            3:
                exit(SecondTwoDim);
            4:
                exit(SecondReg);
            5:
                exit(SecondPrice);
        end;
    end;
}

codeunit 64292 "COD ClearFace Normal Owner" implements "COD ClearFace Owner"
{
    Subtype = Normal;

    var
        Plus: Codeunit "COD ClearFace Plus";
        SecondPlus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        SecondWrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        SecondTwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        SecondReg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        SecondPrice: Codeunit "COD ClearFace Price";

    procedure Fresh(S: Integer; var I: Interface "COD ClearFace Store")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                I := Plus;
            2:
                I := Wrap;
            3:
                I := TwoDim;
            4:
                I := Reg;
            5:
                I := Price;
        end;
    end;

    procedure FreshCodeunit(S: Integer; var Plus2: Codeunit "COD ClearFace Plus"; var Wrap2: Codeunit "COD ClearFace Wrap"; var TwoDim2: Codeunit "COD ClearFace TwoDim"; var Reg2: Codeunit "COD ClearFace Reg"; var Price2: Codeunit "COD ClearFace Price")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                Plus2 := Plus;
            2:
                Wrap2 := Wrap;
            3:
                TwoDim2 := TwoDim;
            4:
                Reg2 := Reg;
            5:
                Price2 := Price;
        end;
    end;

    procedure ClearAllGlobals()
    begin
        ClearAll();
    end;

    procedure WriteX(S: Integer; V: Integer)
    begin
        case S of
            1:
                Plus.Write(V);
            2:
                Wrap.Write(V);
            3:
                TwoDim.Write(V);
            4:
                Reg.Write(V);
            5:
                Price.Write(V);
        end;
    end;

    procedure StateX(S: Integer): Text
    begin
        case S of
            1:
                exit(Plus.State());
            2:
                exit(Wrap.State());
            3:
                exit(TwoDim.State());
            4:
                exit(Reg.State());
            5:
                exit(Price.State());
        end;
    end;

    procedure ShareWithSecond(S: Integer)
    begin
        case S of
            1:
                SecondPlus := Plus;
            2:
                SecondWrap := Wrap;
            3:
                SecondTwoDim := TwoDim;
            4:
                SecondReg := Reg;
            5:
                SecondPrice := Price;
        end;
    end;

    procedure Second(S: Integer): Interface "COD ClearFace Store"
    begin
        case S of
            1:
                exit(SecondPlus);
            2:
                exit(SecondWrap);
            3:
                exit(SecondTwoDim);
            4:
                exit(SecondReg);
            5:
                exit(SecondPrice);
        end;
    end;
}

codeunit 64293 "COD ClearFace TableNo Owner" implements "COD ClearFace Owner"
{
    TableNo = "CLB Row";

    var
        Plus: Codeunit "COD ClearFace Plus";
        SecondPlus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        SecondWrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        SecondTwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        SecondReg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        SecondPrice: Codeunit "COD ClearFace Price";

    procedure Fresh(S: Integer; var I: Interface "COD ClearFace Store")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                I := Plus;
            2:
                I := Wrap;
            3:
                I := TwoDim;
            4:
                I := Reg;
            5:
                I := Price;
        end;
    end;

    procedure FreshCodeunit(S: Integer; var Plus2: Codeunit "COD ClearFace Plus"; var Wrap2: Codeunit "COD ClearFace Wrap"; var TwoDim2: Codeunit "COD ClearFace TwoDim"; var Reg2: Codeunit "COD ClearFace Reg"; var Price2: Codeunit "COD ClearFace Price")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                Plus2 := Plus;
            2:
                Wrap2 := Wrap;
            3:
                TwoDim2 := TwoDim;
            4:
                Reg2 := Reg;
            5:
                Price2 := Price;
        end;
    end;

    procedure ClearAllGlobals()
    begin
        ClearAll();
    end;

    procedure WriteX(S: Integer; V: Integer)
    begin
        case S of
            1:
                Plus.Write(V);
            2:
                Wrap.Write(V);
            3:
                TwoDim.Write(V);
            4:
                Reg.Write(V);
            5:
                Price.Write(V);
        end;
    end;

    procedure StateX(S: Integer): Text
    begin
        case S of
            1:
                exit(Plus.State());
            2:
                exit(Wrap.State());
            3:
                exit(TwoDim.State());
            4:
                exit(Reg.State());
            5:
                exit(Price.State());
        end;
    end;

    procedure ShareWithSecond(S: Integer)
    begin
        case S of
            1:
                SecondPlus := Plus;
            2:
                SecondWrap := Wrap;
            3:
                SecondTwoDim := TwoDim;
            4:
                SecondReg := Reg;
            5:
                SecondPrice := Price;
        end;
    end;

    procedure Second(S: Integer): Interface "COD ClearFace Store"
    begin
        case S of
            1:
                exit(SecondPlus);
            2:
                exit(SecondWrap);
            3:
                exit(SecondTwoDim);
            4:
                exit(SecondReg);
            5:
                exit(SecondPrice);
        end;
    end;
}

codeunit 64294 "COD ClearFace Slots"
{
    var
        GlobalFace: Interface "COD ClearFace Store";
        GlobalList: List of [Interface "COD ClearFace Store"];
        GlobalDict: Dictionary of [Integer, Interface "COD ClearFace Store"];
        KeptPlus: Codeunit "COD ClearFace Plus";
        ElementPlus: array[2] of Codeunit "COD ClearFace Plus";
        KeptWrap: Codeunit "COD ClearFace Wrap";
        ElementWrap: array[2] of Codeunit "COD ClearFace Wrap";
        KeptTwoDim: Codeunit "COD ClearFace TwoDim";
        ElementTwoDim: array[2] of Codeunit "COD ClearFace TwoDim";
        KeptReg: Codeunit "COD ClearFace Reg";
        ElementReg: array[2] of Codeunit "COD ClearFace Reg";
        KeptPrice: Codeunit "COD ClearFace Price";
        ElementPrice: array[2] of Codeunit "COD ClearFace Price";

    // Every slot, one after the other, each with a fresh instance the owner and the slot hold.
    procedure EverySlot(O: Interface "COD ClearFace Owner"; S: Integer; State: Integer; var Observer: Codeunit "Probe Observer")
    var
        Face: Interface "COD ClearFace Store";
        LocalList: List of [Interface "COD ClearFace Store"];
        LocalDict: Dictionary of [Integer, Interface "COD ClearFace Store"];
        Held: Variant;
    begin
        Start(O, S, State, Face);
        O.ClearAllGlobals();
        Report('local', O, S, Face, Observer);

        ByVal(O, S, State, Observer);

        Start(O, S, State, Face);
        ThroughVar(O, S, Face, Observer);

        Start(O, S, State, GlobalFace);
        O.ClearAllGlobals();
        Report('global', O, S, GlobalFace, Observer);
        Clear(GlobalFace);

        Start(O, S, State, Face);
        LocalList.Add(Face);
        Clear(Face);
        O.ClearAllGlobals();
        Report('list local', O, S, LocalList.Get(1), Observer);

        Start(O, S, State, Face);
        GlobalList.Add(Face);
        Clear(Face);
        O.ClearAllGlobals();
        Report('list global', O, S, GlobalList.Get(1), Observer);

        Start(O, S, State, Face);
        LocalDict.Add(1, Face);
        Clear(Face);
        O.ClearAllGlobals();
        Report('dictionary local', O, S, LocalDict.Get(1), Observer);

        Start(O, S, State, Face);
        GlobalDict.Add(1, Face);
        Clear(Face);
        O.ClearAllGlobals();
        Report('dictionary global', O, S, GlobalDict.Get(1), Observer);

        O.FreshCodeunit(S, KeptPlus, KeptWrap, KeptTwoDim, KeptReg, KeptPrice);
        Bring(Kept(S), State);
        O.ClearAllGlobals();
        Report('codeunit', O, S, Kept(S), Observer);

        O.FreshCodeunit(S, ElementPlus[2], ElementWrap[2], ElementTwoDim[2], ElementReg[2], ElementPrice[2]);
        Bring(Element(S), State);
        O.ClearAllGlobals();
        Report('array element', O, S, Element(S), Observer);

        O.FreshCodeunit(S, KeptPlus, KeptWrap, KeptTwoDim, KeptReg, KeptPrice);
        Bring(Kept(S), State);
        MoveToVariant(S, Held);
        O.ClearAllGlobals();
        MoveFromVariant(S, Held);
        Report('variant', O, S, Kept(S), Observer);

        Start(O, S, State, Face);
        O.ShareWithSecond(S);
        Clear(Face);
        O.ClearAllGlobals();
        Report('second global', O, S, O.Second(S), Observer);

        Start(O, S, State, Face);
        Clear(Face);
        O.ClearAllGlobals();
        Observer.Observe('owner only', O.StateX(S));
    end;

    local procedure Start(O: Interface "COD ClearFace Owner"; S: Integer; State: Integer; var Face: Interface "COD ClearFace Store")
    begin
        O.Fresh(S, Face);
        Bring(Face, State);
    end;

    // State 1: no call; 2: a call that writes nothing; 3: a call that writes scalars only; 4: calls that write rows and scalars.
    local procedure Bring(Face: Interface "COD ClearFace Store"; State: Integer)
    begin
        case State of
            2:
                Face.Touch();
            3:
                Face.SetScalars(3);
            4:
                begin
                    Face.Write(3);
                    Face.Write(4);
                end;
        end;
    end;

    local procedure Kept(S: Integer): Interface "COD ClearFace Store"
    begin
        case S of
            1:
                exit(KeptPlus);
            2:
                exit(KeptWrap);
            3:
                exit(KeptTwoDim);
            4:
                exit(KeptReg);
            5:
                exit(KeptPrice);
        end;
    end;

    local procedure Element(S: Integer): Interface "COD ClearFace Store"
    begin
        case S of
            1:
                exit(ElementPlus[2]);
            2:
                exit(ElementWrap[2]);
            3:
                exit(ElementTwoDim[2]);
            4:
                exit(ElementReg[2]);
            5:
                exit(ElementPrice[2]);
        end;
    end;

    local procedure MoveToVariant(S: Integer; var Held: Variant)
    begin
        case S of
            1:
                begin
                    Held := KeptPlus;
                    Clear(KeptPlus);
                end;
            2:
                begin
                    Held := KeptWrap;
                    Clear(KeptWrap);
                end;
            3:
                begin
                    Held := KeptTwoDim;
                    Clear(KeptTwoDim);
                end;
            4:
                begin
                    Held := KeptReg;
                    Clear(KeptReg);
                end;
            5:
                begin
                    Held := KeptPrice;
                    Clear(KeptPrice);
                end;
        end;
    end;

    local procedure MoveFromVariant(S: Integer; Held: Variant)
    begin
        case S of
            1:
                KeptPlus := Held;
            2:
                KeptWrap := Held;
            3:
                KeptTwoDim := Held;
            4:
                KeptReg := Held;
            5:
                KeptPrice := Held;
        end;
    end;

    local procedure Made(O: Interface "COD ClearFace Owner"; S: Integer; State: Integer) Face: Interface "COD ClearFace Store"
    begin
        Start(O, S, State, Face);
    end;

    local procedure ByVal(O: Interface "COD ClearFace Owner"; S: Integer; State: Integer; var Observer: Codeunit "Probe Observer")
    begin
        ClearWithParameter(O, S, Made(O, S, State), Observer);
    end;

    local procedure ClearWithParameter(O: Interface "COD ClearFace Owner"; S: Integer; Face: Interface "COD ClearFace Store"; var Observer: Codeunit "Probe Observer")
    begin
        O.ClearAllGlobals();
        Report('by value', O, S, Face, Observer);
    end;

    local procedure ThroughVar(O: Interface "COD ClearFace Owner"; S: Integer; var Face: Interface "COD ClearFace Store"; var Observer: Codeunit "Probe Observer")
    begin
        O.ClearAllGlobals();
        Report('var', O, S, Face, Observer);
    end;

    local procedure Report(Slot: Text; O: Interface "COD ClearFace Owner"; S: Integer; Face: Interface "COD ClearFace Store"; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe(Slot + ' owner', O.StateX(S));
        Observer.Observe(Slot + ' holder', Face.State());
        Face.Write(5);
        Observer.Observe(Slot + ' owner after holder write', O.StateX(S));
        O.WriteX(S, 7);
        Observer.Observe(Slot + ' holder after owner write', Face.State());
    end;
}

codeunit 64295 "COD ClearFace Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ClearAll_PlainOwner_PlusStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_PlusStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_PlusStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_PlusStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_WrapStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_WrapStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_WrapStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_WrapStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_TwoDimStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 1, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_TwoDimStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 2, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_TwoDimStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 3, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_TwoDimStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 4, Observer);
        Observer.Expect('local owner', 'rows=2 int1=0');
        Observer.Expect('local holder', 'rows=2 int1=0');
        Observer.Expect('local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('by value owner', 'rows=2 int1=0');
        Observer.Expect('by value holder', 'rows=2 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=3 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=4 int1=7');
        Observer.Expect('var owner', 'rows=2 int1=0');
        Observer.Expect('var holder', 'rows=2 int1=0');
        Observer.Expect('var owner after holder write', 'rows=3 int1=5');
        Observer.Expect('var holder after owner write', 'rows=4 int1=7');
        Observer.Expect('global owner', 'rows=2 int1=0');
        Observer.Expect('global holder', 'rows=2 int1=0');
        Observer.Expect('global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list local owner', 'rows=2 int1=0');
        Observer.Expect('list local holder', 'rows=2 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list global owner', 'rows=2 int1=0');
        Observer.Expect('list global holder', 'rows=2 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary local owner', 'rows=2 int1=0');
        Observer.Expect('dictionary local holder', 'rows=2 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary global owner', 'rows=2 int1=0');
        Observer.Expect('dictionary global holder', 'rows=2 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('codeunit owner', 'rows=2 int1=0');
        Observer.Expect('codeunit holder', 'rows=2 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 int1=7');
        Observer.Expect('array element owner', 'rows=2 int1=0');
        Observer.Expect('array element holder', 'rows=2 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=3 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=4 int1=7');
        Observer.Expect('variant owner', 'rows=2 int1=0');
        Observer.Expect('variant holder', 'rows=2 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=3 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=4 int1=7');
        Observer.Expect('second global owner', 'rows=2 int1=0');
        Observer.Expect('second global holder', 'rows=2 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('owner only', 'rows=2 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_RegStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 1, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_RegStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 2, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_RegStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 3, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_RegStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 4, Observer);
        Observer.Expect('local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_PriceStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 1, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_PriceStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 2, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_PriceStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 3, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_PriceStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 4, Observer);
        Observer.Expect('local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=2 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_PlainOwner_WrapStore_InnerStoreHeldToo_SeesReset()
    // CLAIM: with the store inside the wrapper held by another codeunit variable, ClearAll in the owner resets that inner instance in place too: the variable reads the reset store with its rows, and writes through it reach the owner.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Plain Owner";
        Plus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        InnerStore: Codeunit "CLB Store";
    begin
        Initialize();

        Owner.FreshCodeunit(2, Plus, Wrap, TwoDim, Reg, Price);
        Wrap.Write(3);
        Wrap.Inner(InnerStore);
        Owner.ClearAllGlobals();
        Observer.Observe('owner', Owner.StateX(2));
        Observer.Observe('inner', InnerStore.State());
        InnerStore.Write(5);
        Observer.Observe('owner after inner write', Owner.StateX(2));
        Observer.Expect('owner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('inner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0');
        Observer.Expect('owner after inner write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_PlusStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_PlusStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_PlusStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_PlusStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_WrapStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_WrapStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_WrapStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_WrapStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_TwoDimStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 1, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_TwoDimStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 2, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_TwoDimStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 3, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_TwoDimStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 4, Observer);
        Observer.Expect('local owner', 'rows=2 int1=0');
        Observer.Expect('local holder', 'rows=2 int1=0');
        Observer.Expect('local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('by value owner', 'rows=2 int1=0');
        Observer.Expect('by value holder', 'rows=2 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=3 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=4 int1=7');
        Observer.Expect('var owner', 'rows=2 int1=0');
        Observer.Expect('var holder', 'rows=2 int1=0');
        Observer.Expect('var owner after holder write', 'rows=3 int1=5');
        Observer.Expect('var holder after owner write', 'rows=4 int1=7');
        Observer.Expect('global owner', 'rows=2 int1=0');
        Observer.Expect('global holder', 'rows=2 int1=0');
        Observer.Expect('global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list local owner', 'rows=2 int1=0');
        Observer.Expect('list local holder', 'rows=2 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list global owner', 'rows=2 int1=0');
        Observer.Expect('list global holder', 'rows=2 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary local owner', 'rows=2 int1=0');
        Observer.Expect('dictionary local holder', 'rows=2 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary global owner', 'rows=2 int1=0');
        Observer.Expect('dictionary global holder', 'rows=2 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('codeunit owner', 'rows=2 int1=0');
        Observer.Expect('codeunit holder', 'rows=2 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 int1=7');
        Observer.Expect('array element owner', 'rows=2 int1=0');
        Observer.Expect('array element holder', 'rows=2 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=3 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=4 int1=7');
        Observer.Expect('variant owner', 'rows=2 int1=0');
        Observer.Expect('variant holder', 'rows=2 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=3 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=4 int1=7');
        Observer.Expect('second global owner', 'rows=2 int1=0');
        Observer.Expect('second global holder', 'rows=2 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('owner only', 'rows=2 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_RegStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 1, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_RegStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 2, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_RegStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 3, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_RegStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 4, Observer);
        Observer.Expect('local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_PriceStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 1, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_PriceStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 2, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_PriceStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 3, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_PriceStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 4, Observer);
        Observer.Expect('local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=2 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_SIOwner_WrapStore_InnerStoreHeldToo_SeesReset()
    // CLAIM: with the store inside the wrapper held by another codeunit variable, ClearAll in the owner resets that inner instance in place too: the variable reads the reset store with its rows, and writes through it reach the owner.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace SI Owner";
        Plus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        InnerStore: Codeunit "CLB Store";
    begin
        Initialize();

        Owner.FreshCodeunit(2, Plus, Wrap, TwoDim, Reg, Price);
        Wrap.Write(3);
        Wrap.Inner(InnerStore);
        Owner.ClearAllGlobals();
        Observer.Observe('owner', Owner.StateX(2));
        Observer.Observe('inner', InnerStore.State());
        InnerStore.Write(5);
        Observer.Observe('owner after inner write', Owner.StateX(2));
        Observer.Expect('owner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('inner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0');
        Observer.Expect('owner after inner write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_PlusStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_PlusStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_PlusStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_PlusStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_WrapStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_WrapStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_WrapStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_WrapStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_TwoDimStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 1, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_TwoDimStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 2, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_TwoDimStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 3, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_TwoDimStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 4, Observer);
        Observer.Expect('local owner', 'rows=2 int1=0');
        Observer.Expect('local holder', 'rows=2 int1=0');
        Observer.Expect('local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('by value owner', 'rows=2 int1=0');
        Observer.Expect('by value holder', 'rows=2 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=3 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=4 int1=7');
        Observer.Expect('var owner', 'rows=2 int1=0');
        Observer.Expect('var holder', 'rows=2 int1=0');
        Observer.Expect('var owner after holder write', 'rows=3 int1=5');
        Observer.Expect('var holder after owner write', 'rows=4 int1=7');
        Observer.Expect('global owner', 'rows=2 int1=0');
        Observer.Expect('global holder', 'rows=2 int1=0');
        Observer.Expect('global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list local owner', 'rows=2 int1=0');
        Observer.Expect('list local holder', 'rows=2 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list global owner', 'rows=2 int1=0');
        Observer.Expect('list global holder', 'rows=2 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary local owner', 'rows=2 int1=0');
        Observer.Expect('dictionary local holder', 'rows=2 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary global owner', 'rows=2 int1=0');
        Observer.Expect('dictionary global holder', 'rows=2 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('codeunit owner', 'rows=2 int1=0');
        Observer.Expect('codeunit holder', 'rows=2 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 int1=7');
        Observer.Expect('array element owner', 'rows=2 int1=0');
        Observer.Expect('array element holder', 'rows=2 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=3 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=4 int1=7');
        Observer.Expect('variant owner', 'rows=2 int1=0');
        Observer.Expect('variant holder', 'rows=2 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=3 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=4 int1=7');
        Observer.Expect('second global owner', 'rows=2 int1=0');
        Observer.Expect('second global holder', 'rows=2 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('owner only', 'rows=2 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_RegStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 1, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_RegStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 2, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_RegStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 3, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_RegStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 4, Observer);
        Observer.Expect('local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_PriceStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 1, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_PriceStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 2, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_PriceStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 3, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_PriceStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 4, Observer);
        Observer.Expect('local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=2 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_NormalOwner_WrapStore_InnerStoreHeldToo_SeesReset()
    // CLAIM: with the store inside the wrapper held by another codeunit variable, ClearAll in the owner resets that inner instance in place too: the variable reads the reset store with its rows, and writes through it reach the owner.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace Normal Owner";
        Plus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        InnerStore: Codeunit "CLB Store";
    begin
        Initialize();

        Owner.FreshCodeunit(2, Plus, Wrap, TwoDim, Reg, Price);
        Wrap.Write(3);
        Wrap.Inner(InnerStore);
        Owner.ClearAllGlobals();
        Observer.Observe('owner', Owner.StateX(2));
        Observer.Observe('inner', InnerStore.State());
        InnerStore.Write(5);
        Observer.Observe('owner after inner write', Owner.StateX(2));
        Observer.Expect('owner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('inner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0');
        Observer.Expect('owner after inner write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_PlusStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_PlusStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_PlusStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_PlusStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 1, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_WrapStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_WrapStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_WrapStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_WrapStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 2, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_TwoDimStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 1, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_TwoDimStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 2, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_TwoDimStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 3, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_TwoDimStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 3, 4, Observer);
        Observer.Expect('local owner', 'rows=2 int1=0');
        Observer.Expect('local holder', 'rows=2 int1=0');
        Observer.Expect('local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('by value owner', 'rows=2 int1=0');
        Observer.Expect('by value holder', 'rows=2 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=3 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=4 int1=7');
        Observer.Expect('var owner', 'rows=2 int1=0');
        Observer.Expect('var holder', 'rows=2 int1=0');
        Observer.Expect('var owner after holder write', 'rows=3 int1=5');
        Observer.Expect('var holder after owner write', 'rows=4 int1=7');
        Observer.Expect('global owner', 'rows=2 int1=0');
        Observer.Expect('global holder', 'rows=2 int1=0');
        Observer.Expect('global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list local owner', 'rows=2 int1=0');
        Observer.Expect('list local holder', 'rows=2 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list global owner', 'rows=2 int1=0');
        Observer.Expect('list global holder', 'rows=2 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary local owner', 'rows=2 int1=0');
        Observer.Expect('dictionary local holder', 'rows=2 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary global owner', 'rows=2 int1=0');
        Observer.Expect('dictionary global holder', 'rows=2 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('codeunit owner', 'rows=2 int1=0');
        Observer.Expect('codeunit holder', 'rows=2 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 int1=7');
        Observer.Expect('array element owner', 'rows=2 int1=0');
        Observer.Expect('array element holder', 'rows=2 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=3 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=4 int1=7');
        Observer.Expect('variant owner', 'rows=2 int1=0');
        Observer.Expect('variant holder', 'rows=2 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=3 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=4 int1=7');
        Observer.Expect('second global owner', 'rows=2 int1=0');
        Observer.Expect('second global holder', 'rows=2 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('owner only', 'rows=2 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_RegStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 1, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_RegStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 2, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_RegStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 3, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_RegStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 4, 4, Observer);
        Observer.Expect('local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_PriceStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 1, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_PriceStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 2, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_PriceStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 3, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_PriceStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(Owner, 5, 4, Observer);
        Observer.Expect('local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=2 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TableNoOwner_WrapStore_InnerStoreHeldToo_SeesReset()
    // CLAIM: with the store inside the wrapper held by another codeunit variable, ClearAll in the owner resets that inner instance in place too: the variable reads the reset store with its rows, and writes through it reach the owner.
    var
        Observer: Codeunit "Probe Observer";
        Owner: Codeunit "COD ClearFace TableNo Owner";
        Plus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        InnerStore: Codeunit "CLB Store";
    begin
        Initialize();

        Owner.FreshCodeunit(2, Plus, Wrap, TwoDim, Reg, Price);
        Wrap.Write(3);
        Wrap.Inner(InnerStore);
        Owner.ClearAllGlobals();
        Observer.Observe('owner', Owner.StateX(2));
        Observer.Observe('inner', InnerStore.State());
        InnerStore.Write(5);
        Observer.Observe('owner after inner write', Owner.StateX(2));
        Observer.Expect('owner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('inner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0');
        Observer.Expect('owner after inner write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "CLB Row";
    begin
        Row.DeleteAll();
    end;
}

codeunit 64296 "COD ClearFace Test Owner" implements "COD ClearFace Owner"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Plus: Codeunit "COD ClearFace Plus";
        SecondPlus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        SecondWrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        SecondTwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        SecondReg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        SecondPrice: Codeunit "COD ClearFace Price";

    [Test]
    procedure ClearAll_TestOwner_PlusStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 1, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_PlusStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 1, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_PlusStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 1, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_PlusStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 1, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 int1=5 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 int1=7 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 int1=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_WrapStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 2, 1, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_WrapStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 2, 2, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_WrapStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 2, 3, Observer);
        Observer.Expect('local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=1 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=2 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=0 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_WrapStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 2, 4, Observer);
        Observer.Expect('local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('by value owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('by value owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('by value holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('var owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('var owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('var holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('list global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('list global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('list global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary local owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('dictionary global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('codeunit owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('array element owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('array element owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('array element holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('variant owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('variant owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('variant holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('second global owner', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global holder', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('second global owner after holder write', 'rows=3 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=5');
        Observer.Expect('second global holder after owner write', 'rows=4 ref11=75586 refrows=2 ref23=0 int1=7 int3=0 n=7');
        Observer.Expect('owner only', 'rows=2 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_TwoDimStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 3, 1, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_TwoDimStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 3, 2, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_TwoDimStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 3, 3, Observer);
        Observer.Expect('local owner', 'rows=0 int1=0');
        Observer.Expect('local holder', 'rows=0 int1=0');
        Observer.Expect('local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('by value owner', 'rows=0 int1=0');
        Observer.Expect('by value holder', 'rows=0 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=1 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=2 int1=7');
        Observer.Expect('var owner', 'rows=0 int1=0');
        Observer.Expect('var holder', 'rows=0 int1=0');
        Observer.Expect('var owner after holder write', 'rows=1 int1=5');
        Observer.Expect('var holder after owner write', 'rows=2 int1=7');
        Observer.Expect('global owner', 'rows=0 int1=0');
        Observer.Expect('global holder', 'rows=0 int1=0');
        Observer.Expect('global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list local owner', 'rows=0 int1=0');
        Observer.Expect('list local holder', 'rows=0 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('list global owner', 'rows=0 int1=0');
        Observer.Expect('list global holder', 'rows=0 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary local owner', 'rows=0 int1=0');
        Observer.Expect('dictionary local holder', 'rows=0 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 int1=7');
        Observer.Expect('dictionary global owner', 'rows=0 int1=0');
        Observer.Expect('dictionary global holder', 'rows=0 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('codeunit owner', 'rows=0 int1=0');
        Observer.Expect('codeunit holder', 'rows=0 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 int1=7');
        Observer.Expect('array element owner', 'rows=0 int1=0');
        Observer.Expect('array element holder', 'rows=0 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=1 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=2 int1=7');
        Observer.Expect('variant owner', 'rows=0 int1=0');
        Observer.Expect('variant holder', 'rows=0 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=1 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=2 int1=7');
        Observer.Expect('second global owner', 'rows=0 int1=0');
        Observer.Expect('second global holder', 'rows=0 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=1 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=2 int1=7');
        Observer.Expect('owner only', 'rows=0 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_TwoDimStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 3, 4, Observer);
        Observer.Expect('local owner', 'rows=2 int1=0');
        Observer.Expect('local holder', 'rows=2 int1=0');
        Observer.Expect('local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('by value owner', 'rows=2 int1=0');
        Observer.Expect('by value holder', 'rows=2 int1=0');
        Observer.Expect('by value owner after holder write', 'rows=3 int1=5');
        Observer.Expect('by value holder after owner write', 'rows=4 int1=7');
        Observer.Expect('var owner', 'rows=2 int1=0');
        Observer.Expect('var holder', 'rows=2 int1=0');
        Observer.Expect('var owner after holder write', 'rows=3 int1=5');
        Observer.Expect('var holder after owner write', 'rows=4 int1=7');
        Observer.Expect('global owner', 'rows=2 int1=0');
        Observer.Expect('global holder', 'rows=2 int1=0');
        Observer.Expect('global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list local owner', 'rows=2 int1=0');
        Observer.Expect('list local holder', 'rows=2 int1=0');
        Observer.Expect('list local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('list global owner', 'rows=2 int1=0');
        Observer.Expect('list global holder', 'rows=2 int1=0');
        Observer.Expect('list global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('list global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary local owner', 'rows=2 int1=0');
        Observer.Expect('dictionary local holder', 'rows=2 int1=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 int1=7');
        Observer.Expect('dictionary global owner', 'rows=2 int1=0');
        Observer.Expect('dictionary global holder', 'rows=2 int1=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('codeunit owner', 'rows=2 int1=0');
        Observer.Expect('codeunit holder', 'rows=2 int1=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 int1=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 int1=7');
        Observer.Expect('array element owner', 'rows=2 int1=0');
        Observer.Expect('array element holder', 'rows=2 int1=0');
        Observer.Expect('array element owner after holder write', 'rows=3 int1=5');
        Observer.Expect('array element holder after owner write', 'rows=4 int1=7');
        Observer.Expect('variant owner', 'rows=2 int1=0');
        Observer.Expect('variant holder', 'rows=2 int1=0');
        Observer.Expect('variant owner after holder write', 'rows=3 int1=5');
        Observer.Expect('variant holder after owner write', 'rows=4 int1=7');
        Observer.Expect('second global owner', 'rows=2 int1=0');
        Observer.Expect('second global holder', 'rows=2 int1=0');
        Observer.Expect('second global owner after holder write', 'rows=3 int1=5');
        Observer.Expect('second global holder after owner write', 'rows=4 int1=7');
        Observer.Expect('owner only', 'rows=2 int1=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_RegStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 4, 1, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_RegStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 4, 2, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_RegStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 4, 3, Observer);
        Observer.Expect('local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=1 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=2 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=0 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_RegStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 4, 4, Observer);
        Observer.Expect('local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('by value owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('by value owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('by value holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('var owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('var owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('var holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('list global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('list global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('list global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary local owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('dictionary global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('codeunit owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('codeunit owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('codeunit holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('array element owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('array element owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('array element holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('variant owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('variant owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('variant holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('second global owner', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global holder', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Expect('second global owner after holder write', 'rows=3 filter=No.: 5 dec=5.5 flag=true code=MARK nested=5');
        Observer.Expect('second global holder after owner write', 'rows=4 filter=No.: 7 dec=7.5 flag=true code=MARK nested=7');
        Observer.Expect('owner only', 'rows=2 filter= dec=0 flag=false code= nested=0');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_PriceStore_Uncalled_EveryHolderSeesReset()
    // CLAIM: before any call on the instance, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 5, 1, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_PriceStore_Touched_EveryHolderSeesReset()
    // CLAIM: after a call that wrote nothing, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 5, 2, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_PriceStore_Scalars_EveryHolderSeesReset()
    // CLAIM: after a call that wrote scalars only, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 5, 3, Observer);
        Observer.Expect('local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=0 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=1 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=2 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=0 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_PriceStore_Rows_EveryHolderSeesReset()
    // CLAIM: after calls that wrote rows and scalars, ClearAll in the owner resets the one shared instance in place: scalars and references go back, temporary rows stay, and the owner and the holder keep reading and writing it.
    var
        Observer: Codeunit "Probe Observer";
        Slots: Codeunit "COD ClearFace Slots";
    begin
        Initialize();

        Slots.EverySlot(this, 5, 4, Observer);
        Observer.Expect('local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('by value owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('by value owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('by value holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('var owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('var owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('var holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('list global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('list global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('list global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary local owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary local owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary local holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('dictionary global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('dictionary global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('dictionary global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('codeunit owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('codeunit owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('codeunit holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('array element owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('array element owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('array element holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('variant owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('variant owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('variant holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('second global owner', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global holder', 'rows=2 kind=0 int=0 label=store label');
        Observer.Expect('second global owner after holder write', 'rows=3 kind=2 int=5 label=store label');
        Observer.Expect('second global holder after owner write', 'rows=4 kind=2 int=7 label=store label');
        Observer.Expect('owner only', 'rows=2 kind=0 int=0 label=store label');
        Observer.Verify();
    end;

    [Test]
    procedure ClearAll_TestOwner_WrapStore_InnerStoreHeldToo_SeesReset()
    // CLAIM: with the store inside the wrapper held by another codeunit variable, ClearAll in the owner resets that inner instance in place too: the variable reads the reset store with its rows, and writes through it reach the owner.
    var
        Observer: Codeunit "Probe Observer";
        Plus: Codeunit "COD ClearFace Plus";
        Wrap: Codeunit "COD ClearFace Wrap";
        TwoDim: Codeunit "COD ClearFace TwoDim";
        Reg: Codeunit "COD ClearFace Reg";
        Price: Codeunit "COD ClearFace Price";
        InnerStore: Codeunit "CLB Store";
    begin
        Initialize();

        this.FreshCodeunit(2, Plus, Wrap, TwoDim, Reg, Price);
        Wrap.Write(3);
        Wrap.Inner(InnerStore);
        this.ClearAllGlobals();
        Observer.Observe('owner', this.StateX(2));
        Observer.Observe('inner', InnerStore.State());
        InnerStore.Write(5);
        Observer.Observe('owner after inner write', this.StateX(2));
        Observer.Expect('owner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0 n=0');
        Observer.Expect('inner', 'rows=1 ref11=0 refrows=- ref23=0 int1=0 int3=0');
        Observer.Expect('owner after inner write', 'rows=2 ref11=75586 refrows=1 ref23=0 int1=5 int3=0 n=0');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "CLB Row";
    begin
        Row.DeleteAll();
    end;

    procedure Fresh(S: Integer; var I: Interface "COD ClearFace Store")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                I := Plus;
            2:
                I := Wrap;
            3:
                I := TwoDim;
            4:
                I := Reg;
            5:
                I := Price;
        end;
    end;

    procedure FreshCodeunit(S: Integer; var Plus2: Codeunit "COD ClearFace Plus"; var Wrap2: Codeunit "COD ClearFace Wrap"; var TwoDim2: Codeunit "COD ClearFace TwoDim"; var Reg2: Codeunit "COD ClearFace Reg"; var Price2: Codeunit "COD ClearFace Price")
    begin
        Clear(Plus);
        Clear(SecondPlus);
        Clear(Wrap);
        Clear(SecondWrap);
        Clear(TwoDim);
        Clear(SecondTwoDim);
        Clear(Reg);
        Clear(SecondReg);
        Clear(Price);
        Clear(SecondPrice);
        case S of
            1:
                Plus2 := Plus;
            2:
                Wrap2 := Wrap;
            3:
                TwoDim2 := TwoDim;
            4:
                Reg2 := Reg;
            5:
                Price2 := Price;
        end;
    end;

    procedure ClearAllGlobals()
    begin
        ClearAll();
    end;

    procedure WriteX(S: Integer; V: Integer)
    begin
        case S of
            1:
                Plus.Write(V);
            2:
                Wrap.Write(V);
            3:
                TwoDim.Write(V);
            4:
                Reg.Write(V);
            5:
                Price.Write(V);
        end;
    end;

    procedure StateX(S: Integer): Text
    begin
        case S of
            1:
                exit(Plus.State());
            2:
                exit(Wrap.State());
            3:
                exit(TwoDim.State());
            4:
                exit(Reg.State());
            5:
                exit(Price.State());
        end;
    end;

    procedure ShareWithSecond(S: Integer)
    begin
        case S of
            1:
                SecondPlus := Plus;
            2:
                SecondWrap := Wrap;
            3:
                SecondTwoDim := TwoDim;
            4:
                SecondReg := Reg;
            5:
                SecondPrice := Price;
        end;
    end;

    procedure Second(S: Integer): Interface "COD ClearFace Store"
    begin
        case S of
            1:
                exit(SecondPlus);
            2:
                exit(SecondWrap);
            3:
                exit(SecondTwoDim);
            4:
                exit(SecondReg);
            5:
                exit(SecondPrice);
        end;
    end;
}
