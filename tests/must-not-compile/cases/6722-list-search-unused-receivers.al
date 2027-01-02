// @depends
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// @expect AL0192 | The return value must be used for the method 'Contains'
// @expect AL0192 | The return value must be used for the method 'IndexOf'
// @expect AL0192 | The return value must be used for the method 'LastIndexOf'
// A List search called as a statement on every kind of receiver (al-runner issue 12930): a local, a quoted name, a parameter,
// a `var` parameter, a named return value, a global, `this.`, the result of a procedure or of a built-in method, parentheses.
table 53924 "MNC LSU Tab"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    procedure L(): List of [Integer]
    begin
    end;
}
interface "MNC LSU IfC"
{
    procedure L(): List of [Integer];
}
enum 53924 "MNC LSU EnC"
{
    value(0; A) { }
}
codeunit 53924 "MNC LSU CuC"
{
    procedure L(): List of [Integer]
    begin
    end;
}
codeunit 53925 "MNC LSU Receivers"
{
    var
        G: List of [Integer];

    procedure P(A: List of [Integer]; var R: List of [Integer]) Ret: List of [Integer]
    var
        L: List of [Integer];
        "My List": List of [Integer];
        LL: List of [List of [Integer]];
        D: Dictionary of [Integer, List of [Integer]];
        Cu: Codeunit "MNC LSU CuC";
        Rec: Record "MNC LSU Tab";
        Ifc: Interface "MNC LSU IfC";
        En: Enum "MNC LSU EnC";
        J: JsonObject;
        H: HttpHeaders;
        T: Text;
        MI: ModuleInfo;
        MD: ModuleDependencyInfo;
    begin
        L.Contains(1);
        L.IndexOf(1);
        L.LastIndexOf(1);
        "My List".Contains(1);
        "My List".IndexOf(1);
        "My List".LastIndexOf(1);
        A.Contains(1);
        A.IndexOf(1);
        A.LastIndexOf(1);
        R.Contains(1);
        R.IndexOf(1);
        R.LastIndexOf(1);
        Ret.Contains(1);
        Ret.IndexOf(1);
        Ret.LastIndexOf(1);
        G.Contains(1);
        G.IndexOf(1);
        G.LastIndexOf(1);
        this.G.Contains(1);
        this.G.IndexOf(1);
        this.G.LastIndexOf(1);
        F().Contains(1);
        F().IndexOf(1);
        F().LastIndexOf(1);
        F.Contains(1);
        F.IndexOf(1);
        F.LastIndexOf(1);
        Cu.L().Contains(1);
        Cu.L().IndexOf(1);
        Cu.L().LastIndexOf(1);
        Rec.L().Contains(1);
        Rec.L().IndexOf(1);
        Rec.L().LastIndexOf(1);
        Ifc.L().Contains(1);
        Ifc.L().IndexOf(1);
        Ifc.L().LastIndexOf(1);
        LL.Get(1).Contains(1);
        LL.Get(1).IndexOf(1);
        LL.Get(1).LastIndexOf(1);
        L.GetRange(1, 1).Contains(1);
        L.GetRange(1, 1).IndexOf(1);
        L.GetRange(1, 1).LastIndexOf(1);
        D.Get(1).Contains(1);
        D.Get(1).IndexOf(1);
        D.Get(1).LastIndexOf(1);
        D.Keys().Contains(1);
        D.Keys().IndexOf(1);
        D.Keys().LastIndexOf(1);
        D.Keys.Contains(1);
        D.Keys.IndexOf(1);
        D.Keys.LastIndexOf(1);
        J.Keys().Contains('a');
        J.Keys().IndexOf('a');
        J.Keys().LastIndexOf('a');
        H.Keys().Contains('a');
        H.Keys().IndexOf('a');
        H.Keys().LastIndexOf('a');
        T.Split(',').Contains('a');
        T.Split(',').IndexOf('a');
        T.Split(',').LastIndexOf('a');
        En.Names().Contains('a');
        En.Names().IndexOf('a');
        En.Names().LastIndexOf('a');
        En.Ordinals().Contains(1);
        En.Ordinals().IndexOf(1);
        En.Ordinals().LastIndexOf(1);
        MI.Dependencies().Contains(MD);
        MI.Dependencies().IndexOf(MD);
        MI.Dependencies().LastIndexOf(MD);
        (L).Contains(1);
        (L).IndexOf(1);
        (L).LastIndexOf(1);
        (T.Split(',')).Contains('a');
        (T.Split(',')).IndexOf('a');
        (T.Split(',')).LastIndexOf('a');
    end;

    procedure F(): List of [Integer]
    begin
    end;
}
