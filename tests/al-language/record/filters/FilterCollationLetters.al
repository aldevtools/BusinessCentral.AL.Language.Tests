// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-entering-criteria-in-filters
// Scope: in-scope. The order of the Latin-1 letters and the common Latin Extended-A letters in Code and Text keys, and range and
//   comparison filters with such letters as bound and as value.
// Fixtures used: Probe Observer (codeunit 69160); own tables 99260 (Code and Text secondary keys), 99261 (Code primary key),
//   99262 (Text primary key), test codeunit 99260
// Probe: from al-runner issue 12244. Every literal asserted below is what BC 28.5 produced; the corpus CI matrix checks it on all versions.
// Facts: every capital letter (Code) and capital and small letter (Text), alone and followed by 1, in key order; the rows of x..y, ..x,
//   x.., <x, <=x, >x and >=x over that set; equality and ranges of ß against ss and Æ against AE; primary keys that differ only so.
// Not asserted: the key order of a temporary record and the order of the AL operator '<' over the whole set, and the filters that end at
//   the end of the set on a temporary record. BC on Linux (28.5) put Å before Ä and Ã, and Þ after Z, there; an outside measurement on
//   Windows gave a temporary record the order of the stored one for Å and Ä. Not measured on Windows here.
// BC versions: 27, 28, 29

// local object: its own keys, views and triggers are what the test measures
table 99260 "FC Letter Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntryNo; Integer) { }
        field(2; C; Code[20]) { }
        field(3; T; Text[20]) { }
    }
    keys
    {
        key(PK; EntryNo) { Clustered = true; }
        key(KC; C) { }
        key(KT; T) { }
    }
}

// local object: its own keys, views and triggers are what the test measures
table 99261 "FC Letter Code Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// local object: its own keys, views and triggers are what the test measures
table 99262 "FC Letter Text Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Text[20]) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 99260 "Filter Collation Letters"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Capitals(): Text
    begin
        exit('A B C D E F G H I J K L M N O P Q R S T U V W X Y Z À Á Â Ã Ä Å Æ Ç Č Ć Ð Đ È É Ê Ë Ì Í Î Ï ı Ł Ñ Ò Ó Ô Õ Ö Ø Œ Š Þ Ù Ú Û Ü Ý Ÿ Ž ß');
    end;

    local procedure Smalls(): Text
    begin
        exit('a b c d e f g h i j k l m n o p q r s t u v w x y z à á â ã ä å æ ç č ć ð đ è é ê ë ì í î ï ł ñ ò ó ô õ ö ø œ š þ ù ú û ü ý ÿ ž');
    end;

    // The key order BC gives the Code values. '=' joins two neighbours that SetRange on the first also finds.
    local procedure CodeOrder(): Text
    begin
        exit('A Á À Â Ä Ã Å A1 Á1 À1 Â1 Ä1 Ã1 Å1 Æ Æ1 B B1 C Ć Č Ç C1 Ć1 Č1 Ç1 D Đ Ð D1 Đ1 Ð1 E É È Ê Ë E1 É1 È1 Ê1 Ë1 F F1 G G1 H H1 ' +
            'I=I Í Ì Î Ï I1=I1 Í1 Ì1 Î1 Ï1 J J1 K K1 L Ł L1 Ł1 M M1 N Ñ N1 Ñ1 O Ó Ò Ô Ö Õ Ø O1 Ó1 Ò1 Ô1 Ö1 Õ1 Ø1 Œ Œ1 P P1 Q Q1 R R1 ' +
            'S Š S1 Š1 ß ß1 T T1 Þ Þ1 U Ú Ù Û Ü U1 Ú1 Ù1 Û1 Ü1 V V1 W W1 X X1 Y Ý Ÿ Y1 Ý1 Ÿ1 Z Ž Z1 Ž1');
    end;

    local procedure TextOrder(): Text
    begin
        exit('a A á Á à À â Â ä Ä ã Ã å Å a1 A1 á1 Á1 à1 À1 â1 Â1 ä1 Ä1 ã1 Ã1 å1 Å1 æ Æ æ1 Æ1 b B b1 B1 c C ć Ć č Č ç Ç c1 C1 ć1 Ć1 č1 Č1 ç1 Ç1 ' +
            'd D đ Đ ð Ð d1 D1 đ1 Đ1 ð1 Ð1 e E é É è È ê Ê ë Ë e1 E1 é1 É1 è1 È1 ê1 Ê1 ë1 Ë1 f F f1 F1 g G g1 G1 h H h1 H1 ' +
            'i I ı í Í ì Ì î Î ï Ï i1 I1 ı1 í1 Í1 ì1 Ì1 î1 Î1 ï1 Ï1 j J j1 J1 k K k1 K1 l L ł Ł l1 L1 ł1 Ł1 m M m1 M1 n N ñ Ñ n1 N1 ñ1 Ñ1 ' +
            'o O ó Ó ò Ò ô Ô ö Ö õ Õ ø Ø o1 O1 ó1 Ó1 ò1 Ò1 ô1 Ô1 ö1 Ö1 õ1 Õ1 ø1 Ø1 œ Œ œ1 Œ1 p P p1 P1 q Q q1 Q1 r R r1 R1 ' +
            's S š Š s1 S1 š1 Š1 ß ß1 t T t1 T1 þ Þ þ1 Þ1 u U ú Ú ù Ù û Û ü Ü u1 U1 ú1 Ú1 ù1 Ù1 û1 Û1 ü1 Ü1 v V v1 V1 w W w1 W1 x X x1 X1 ' +
            'y Y ý Ý ÿ Ÿ y1 Y1 ý1 Ý1 ÿ1 Ÿ1 z Z ž Ž z1 Z1 ž1 Ž1');
    end;

    local procedure Values(ForCode: Boolean): List of [Text]
    var
        Result: List of [Text];
        All: Text;
        V: Text;
    begin
        All := Capitals();
        if not ForCode then
            All := All + ' ' + Smalls();
        foreach V in All.Split(' ') do begin
            Result.Add(V);
            Result.Add(V + '1');
        end;
        exit(Result);
    end;

    local procedure Add(var R: Record "FC Letter Row"; ForCode: Boolean; N: Integer; V: Text)
    begin
        R.Init();
        R.EntryNo := N;
        if ForCode then
            R.C := CopyStr(V, 1, 20)
        else
            R.T := CopyStr(V, 1, 20);
        R.Insert();
    end;

    local procedure Seed(var R: Record "FC Letter Row"; ForCode: Boolean)
    var
        V: Text;
        N: Integer;
    begin
        R.Reset();
        R.DeleteAll();
        foreach V in Values(ForCode) do begin
            N += 1;
            Add(R, ForCode, N, V);
        end;
    end;

    local procedure ValueOf(var R: Record "FC Letter Row"; ForCode: Boolean): Text
    begin
        if ForCode then
            exit(R.C);
        exit(R.T);
    end;

    local procedure SetKeyFor(var R: Record "FC Letter Row"; ForCode: Boolean)
    begin
        R.Reset();
        if ForCode then
            R.SetCurrentKey(C)
        else
            R.SetCurrentKey(T);
    end;

    local procedure KeyOrder(var R: Record "FC Letter Row"; ForCode: Boolean) Result: Text
    var
        Nos: List of [Integer];
        Vals: List of [Text];
        I: Integer;
    begin
        SetKeyFor(R, ForCode);
        if R.FindSet() then
            repeat
                Nos.Add(R.EntryNo);
                Vals.Add(ValueOf(R, ForCode));
            until R.Next() = 0;
        for I := 1 to Vals.Count() do begin
            if I > 1 then begin
                R.Reset();
                R.SetRange(EntryNo, Nos.Get(I));
                if ForCode then
                    R.SetRange(C, CopyStr(Vals.Get(I - 1), 1, 20))
                else
                    R.SetRange(T, CopyStr(Vals.Get(I - 1), 1, 20));
                if R.IsEmpty() then
                    Result += ' '
                else
                    Result += '=';
            end;
            Result += Vals.Get(I);
        end;
        R.Reset();
    end;

    // The rows of a filter as runs of neighbours in the key order: first>last, or one value.
    local procedure Runs(var R: Record "FC Letter Row"; ForCode: Boolean; FilterText: Text) Result: Text
    var
        Position: Dictionary of [Integer, Integer];
        Vals: List of [Text];
        N: Integer;
        First: Integer;
        Last: Integer;
        P: Integer;
    begin
        SetKeyFor(R, ForCode);
        if R.FindSet() then
            repeat
                N += 1;
                Position.Add(R.EntryNo, N);
                Vals.Add(ValueOf(R, ForCode));
            until R.Next() = 0;
        if ForCode then
            R.SetFilter(C, FilterText)
        else
            R.SetFilter(T, FilterText);
        if R.FindSet() then
            repeat
                P := Position.Get(R.EntryNo);
                if (First <> 0) and (P <> Last + 1) then begin
                    Result += Run(Vals, First, Last) + ',';
                    First := 0;
                end;
                if First = 0 then
                    First := P;
                Last := P;
            until R.Next() = 0;
        if First <> 0 then
            Result += Run(Vals, First, Last);
        R.Reset();
    end;

    local procedure Run(Vals: List of [Text]; First: Integer; Last: Integer): Text
    begin
        if First = Last then
            exit(Vals.Get(First));
        exit(Vals.Get(First) + '>' + Vals.Get(Last));
    end;

    local procedure RowsOfFilters(var R: Record "FC Letter Row"; ForCode: Boolean; FilterList: Text) Result: Text
    var
        F: Text;
    begin
        Seed(R, ForCode);
        foreach F in FilterList.Split('|') do
            Result += F + ' : ' + Runs(R, ForCode, F) + ' ; ';
    end;

    local procedure Check(ForCode: Boolean; FilterList: Text; Expected: Text)
    var
        R: Record "FC Letter Row";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('stored', RowsOfFilters(R, ForCode, FilterList));
        Observer.Expect('stored', Expected);
        Observer.Verify();
    end;

    local procedure CheckStoredAndTemporary(ForCode: Boolean; FilterList: Text; Expected: Text)
    var
        R: Record "FC Letter Row";
        TempR: Record "FC Letter Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('stored', RowsOfFilters(R, ForCode, FilterList));
        Observer.Observe('temporary', RowsOfFilters(TempR, ForCode, FilterList));
        Observer.Expect('stored', Expected);
        Observer.Expect('temporary', Expected);
        Observer.Verify();
    end;

    local procedure RangeFilters(): Text
    begin
        exit('A..B|C..D|E..F|I..J|U..V|Y..Z|N..O|S..T|Ä..Å1|Á1..À1|Æ..B|L..M|A.1..AB');
    end;

    local procedure Bounds(Prefix: Text; Suffix: Text) Result: Text
    var
        B: Text;
    begin
        foreach B in 'A1|Ä1|Ç|É|Ñ1|O|Ø|ß|Æ|Đ|Ł|Þ|Z'.Split('|') do begin
            if Result <> '' then
                Result += '|';
            Result += Prefix + B + Suffix;
        end;
    end;

    [Test]
    procedure CodeSecondaryKeyOrder()
    var
        R: Record "FC Letter Row";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(R, true);
        Observer.Observe('order', KeyOrder(R, true));
        Observer.Expect('order', CodeOrder());
        Observer.Verify();
    end;

    [Test]
    procedure TextSecondaryKeyOrder()
    var
        R: Record "FC Letter Row";
        Observer: Codeunit "Probe Observer";
    begin
        Seed(R, false);
        Observer.Observe('order', KeyOrder(R, false));
        Observer.Expect('order', TextOrder());
        Observer.Verify();
    end;

    // A Code value stores the dotless i as I, so it cannot be inserted a second time.
    [Test]
    procedure CodePrimaryKeyOrder()
    var
        R: Record "FC Letter Code Key";
        Observer: Codeunit "Probe Observer";
        V: Text;
        Order: Text;
        Rejected: Text;
    begin
        R.DeleteAll();
        foreach V in Values(true) do begin
            R.K := CopyStr(V, 1, 20);
            if not R.Insert() then
                Rejected += V + ' ';
        end;
        if R.FindSet() then
            repeat
                Order += R.K + ' ';
            until R.Next() = 0;
        Observer.Observe('order', Order);
        Observer.Observe('rejected', Rejected);
        Observer.Expect('order', CodeOrder().Replace('I=I', 'I').Replace('I1=I1', 'I1') + ' ');
        Observer.Expect('rejected', 'ı ı1 ');
        Observer.Verify();
    end;

    [Test]
    procedure TextPrimaryKeyOrder()
    var
        R: Record "FC Letter Text Key";
        Observer: Codeunit "Probe Observer";
        V: Text;
        Order: Text;
        Rejected: Text;
    begin
        R.DeleteAll();
        foreach V in Values(false) do begin
            R.K := CopyStr(V, 1, 20);
            if not R.Insert() then
                Rejected += V + ' ';
        end;
        if R.FindSet() then
            repeat
                Order += R.K + ' ';
            until R.Next() = 0;
        Observer.Observe('order', Order);
        Observer.Observe('rejected', Rejected);
        Observer.Expect('order', TextOrder() + ' ');
        Observer.Expect('rejected', '');
        Observer.Verify();
    end;

    [Test]
    procedure CodeRange()
    begin
        Check(true, RangeFilters(),
            'A..B : A>B ; C..D : C>D ; E..F : E>F ; I..J : I>J ; U..V : U>V ; Y..Z : Y>Z ; N..O : N>O ; S..T : S>T ; Ä..Å1 : Ä>Å1 ; ' +
            'Á1..À1 : Á1>À1 ; Æ..B : Æ>B ; L..M : L>M ; A.1..AB : A1>Å1 ; ');
    end;

    [Test]
    procedure CodeUpTo()
    begin
        CheckStoredAndTemporary(true, Bounds('..', ''),
            '..A1 : A>A1 ; ..Ä1 : A>Ä1 ; ..Ç : A>Ç ; ..É : A>É ; ..Ñ1 : A>Ñ1 ; ..O : A>O ; ..Ø : A>Ø ; ..ß : A>ß ; ..Æ : A>Æ ; ' +
            '..Đ : A>Đ ; ..Ł : A>Ł ; ..Þ : A>Þ ; ..Z : A>Z ; ');
    end;

    [Test]
    procedure CodeFrom()
    begin
        Check(true, Bounds('', '..'),
            'A1.. : A1>Ž1 ; Ä1.. : Ä1>Ž1 ; Ç.. : Ç>Ž1 ; É.. : É>Ž1 ; Ñ1.. : Ñ1>Ž1 ; O.. : O>Ž1 ; Ø.. : Ø>Ž1 ; ß.. : ß>Ž1 ; ' +
            'Æ.. : Æ>Ž1 ; Đ.. : Đ>Ž1 ; Ł.. : Ł>Ž1 ; Þ.. : Þ>Ž1 ; Z.. : Z>Ž1 ; ');
    end;

    [Test]
    procedure CodeLess()
    begin
        Check(true, Bounds('<', ''),
            '<A1 : A>Å ; <Ä1 : A>Â1 ; <Ç : A>Č ; <É : A>E ; <Ñ1 : A>N1 ; <O : A>Ñ1 ; <Ø : A>Õ ; <ß : A>Š1 ; <Æ : A>Å1 ; <Đ : A>D ; ' +
            '<Ł : A>L ; <Þ : A>T1 ; <Z : A>Ÿ1 ; ');
    end;

    [Test]
    procedure CodeLessOrEqual()
    begin
        CheckStoredAndTemporary(true, Bounds('<=', ''),
            '<=A1 : A>A1 ; <=Ä1 : A>Ä1 ; <=Ç : A>Ç ; <=É : A>É ; <=Ñ1 : A>Ñ1 ; <=O : A>O ; <=Ø : A>Ø ; <=ß : A>ß ; <=Æ : A>Æ ; ' +
            '<=Đ : A>Đ ; <=Ł : A>Ł ; <=Þ : A>Þ ; <=Z : A>Z ; ');
    end;

    [Test]
    procedure CodeGreater()
    begin
        Check(true, Bounds('>', ''),
            '>A1 : Á1>Ž1 ; >Ä1 : Ã1>Ž1 ; >Ç : C1>Ž1 ; >É : È>Ž1 ; >Ñ1 : O>Ž1 ; >O : Ó>Ž1 ; >Ø : O1>Ž1 ; >ß : ß1>Ž1 ; >Æ : Æ1>Ž1 ; ' +
            '>Đ : Ð>Ž1 ; >Ł : L1>Ž1 ; >Þ : Þ1>Ž1 ; >Z : Ž>Ž1 ; ');
    end;

    [Test]
    procedure CodeGreaterOrEqual()
    begin
        Check(true, Bounds('>=', ''),
            '>=A1 : A1>Ž1 ; >=Ä1 : Ä1>Ž1 ; >=Ç : Ç>Ž1 ; >=É : É>Ž1 ; >=Ñ1 : Ñ1>Ž1 ; >=O : O>Ž1 ; >=Ø : Ø>Ž1 ; >=ß : ß>Ž1 ; ' +
            '>=Æ : Æ>Ž1 ; >=Đ : Đ>Ž1 ; >=Ł : Ł>Ž1 ; >=Þ : Þ>Ž1 ; >=Z : Z>Ž1 ; ');
    end;

    [Test]
    procedure TextRange()
    begin
        Check(false, RangeFilters() + '|a..b|e..f|a..A|á..à',
            'A..B : A>B ; C..D : C>D ; E..F : E>F ; I..J : I>J ; U..V : U>V ; Y..Z : Y>Z ; N..O : N>O ; S..T : S>T ; Ä..Å1 : Ä>Å1 ; ' +
            'Á1..À1 : Á1>À1 ; Æ..B : Æ>B ; L..M : L>M ; A.1..AB : a1>Å1 ; a..b : a>b ; e..f : e>f ; a..A : a>A ; á..à : á>à ; ');
    end;

    [Test]
    procedure TextUpTo()
    begin
        CheckStoredAndTemporary(false, Bounds('..', '') + '|..a|..é|..ø',
            '..A1 : a>A1 ; ..Ä1 : a>Ä1 ; ..Ç : a>Ç ; ..É : a>É ; ..Ñ1 : a>Ñ1 ; ..O : a>O ; ..Ø : a>Ø ; ..ß : a>ß ; ..Æ : a>Æ ; ' +
            '..Đ : a>Đ ; ..Ł : a>Ł ; ..Þ : a>Þ ; ..Z : a>Z ; ..a : a ; ..é : a>é ; ..ø : a>ø ; ');
    end;

    [Test]
    procedure TextFrom()
    begin
        Check(false, Bounds('', '..') + '|a..|é..|ø..',
            'A1.. : A1>Ž1 ; Ä1.. : Ä1>Ž1 ; Ç.. : Ç>Ž1 ; É.. : É>Ž1 ; Ñ1.. : Ñ1>Ž1 ; O.. : O>Ž1 ; Ø.. : Ø>Ž1 ; ß.. : ß>Ž1 ; ' +
            'Æ.. : Æ>Ž1 ; Đ.. : Đ>Ž1 ; Ł.. : Ł>Ž1 ; Þ.. : Þ>Ž1 ; Z.. : Z>Ž1 ; a.. : a>Ž1 ; é.. : é>Ž1 ; ø.. : ø>Ž1 ; ');
    end;

    [Test]
    procedure TextLess()
    begin
        Check(false, Bounds('<', '') + '|<a|<é|<ø',
            '<A1 : a>a1 ; <Ä1 : a>ä1 ; <Ç : a>ç ; <É : a>é ; <Ñ1 : a>ñ1 ; <O : a>o ; <Ø : a>ø ; <ß : a>Š1 ; <Æ : a>æ ; <Đ : a>đ ; ' +
            '<Ł : a>ł ; <Þ : a>þ ; <Z : a>z ; <a :  ; <é : a>E ; <ø : a>Õ ; ');
    end;

    [Test]
    procedure TextLessOrEqual()
    begin
        CheckStoredAndTemporary(false, Bounds('<=', '') + '|<=a|<=é|<=ø',
            '<=A1 : a>A1 ; <=Ä1 : a>Ä1 ; <=Ç : a>Ç ; <=É : a>É ; <=Ñ1 : a>Ñ1 ; <=O : a>O ; <=Ø : a>Ø ; <=ß : a>ß ; <=Æ : a>Æ ; ' +
            '<=Đ : a>Đ ; <=Ł : a>Ł ; <=Þ : a>Þ ; <=Z : a>Z ; <=a : a ; <=é : a>é ; <=ø : a>ø ; ');
    end;

    [Test]
    procedure TextGreater()
    begin
        Check(false, Bounds('>', '') + '|>a|>é|>ø',
            '>A1 : á1>Ž1 ; >Ä1 : ã1>Ž1 ; >Ç : c1>Ž1 ; >É : è>Ž1 ; >Ñ1 : o>Ž1 ; >O : ó>Ž1 ; >Ø : o1>Ž1 ; >ß : ß1>Ž1 ; >Æ : æ1>Ž1 ; ' +
            '>Đ : ð>Ž1 ; >Ł : l1>Ž1 ; >Þ : þ1>Ž1 ; >Z : ž>Ž1 ; >a : A>Ž1 ; >é : É>Ž1 ; >ø : Ø>Ž1 ; ');
    end;

    [Test]
    procedure TextGreaterOrEqual()
    begin
        Check(false, Bounds('>=', '') + '|>=a|>=é|>=ø',
            '>=A1 : A1>Ž1 ; >=Ä1 : Ä1>Ž1 ; >=Ç : Ç>Ž1 ; >=É : É>Ž1 ; >=Ñ1 : Ñ1>Ž1 ; >=O : O>Ž1 ; >=Ø : Ø>Ž1 ; >=ß : ß>Ž1 ; ' +
            '>=Æ : Æ>Ž1 ; >=Đ : Đ>Ž1 ; >=Ł : Ł>Ž1 ; >=Þ : Þ>Ž1 ; >=Z : Z>Ž1 ; >=a : a>Ž1 ; >=é : é>Ž1 ; >=ø : ø>Ž1 ; ');
    end;

    local procedure Expansions(var R: Record "FC Letter Row"; ForCode: Boolean; Filters: Boolean) Result: Text
    var
        Listed: Text;
        V: Text;
        F: Text;
        N: Integer;
    begin
        Listed := 'ß SS ss Straße Strasse Æ AE Ae æ ae Ærø AErø Œ OE st AF SR';
        R.Reset();
        R.DeleteAll();
        foreach V in Listed.Split(' ') do begin
            N += 1;
            Add(R, ForCode, N, V);
        end;
        if not Filters then begin
            Result := 'order ' + KeyOrder(R, ForCode) + ' ; ';
            foreach V in Listed.Split(' ') do begin
                SetKeyFor(R, ForCode);
                if ForCode then
                    R.SetRange(C, CopyStr(V, 1, 20))
                else
                    R.SetRange(T, CopyStr(V, 1, 20));
                Result += '=' + V + ' : ' + Found(R, ForCode) + ' ; ';
            end;
        end else
            foreach F in 'ß..ß|ss..ss|ss..st|SR..ß|ß..st|Æ..Æ|AE..AE|AE..AF|..Æ|Æ..|<Æ|>AE|<ß|>ss|<>ß|<>Æ'.Split('|') do begin
                SetKeyFor(R, ForCode);
                if ForCode then
                    R.SetFilter(C, F)
                else
                    R.SetFilter(T, F);
                Result += F + ' : ' + Found(R, ForCode) + ' ; ';
            end;
        R.Reset();
    end;

    local procedure Found(var R: Record "FC Letter Row"; ForCode: Boolean) Result: Text
    begin
        if R.FindSet() then
            repeat
                Result += ValueOf(R, ForCode) + ' ';
            until R.Next() = 0;
    end;

    local procedure CheckExpansions(ForCode: Boolean; Filters: Boolean; Expected: Text)
    var
        R: Record "FC Letter Row";
        TempR: Record "FC Letter Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('stored', Expansions(R, ForCode, Filters));
        Observer.Observe('temporary', Expansions(TempR, ForCode, Filters));
        Observer.Expect('stored', Expected);
        Observer.Expect('temporary', Expected);
        Observer.Verify();
    end;

    [Test]
    procedure CodeExpansionEquality()
    begin
        CheckExpansions(true, false,
            'order Æ=AE=AE=Æ=AE ÆRØ=AERØ AF Œ=OE SR ß SS=SS ST STRAßE STRASSE ; =ß : ß  ; =SS : SS SS  ; =ss : SS SS  ; ' +
            '=Straße : STRAßE  ; =Strasse : STRASSE  ; =Æ : Æ AE AE Æ AE  ; =AE : Æ AE AE Æ AE  ; =Ae : Æ AE AE Æ AE  ; ' +
            '=æ : Æ AE AE Æ AE  ; =ae : Æ AE AE Æ AE  ; =Ærø : ÆRØ AERØ  ; =AErø : ÆRØ AERØ  ; =Œ : Œ OE  ; =OE : Œ OE  ; ' +
            '=st : ST  ; =AF : AF  ; =SR : SR  ; ');
    end;

    [Test]
    procedure CodeExpansionRanges()
    begin
        CheckExpansions(true, true,
            'ß..ß : ß  ; ss..ss : SS SS  ; ss..st : SS SS ST  ; SR..ß : SR ß  ; ß..st : ß SS SS ST  ; Æ..Æ : Æ AE AE Æ AE  ; ' +
            'AE..AE : Æ AE AE Æ AE  ; AE..AF : Æ AE AE Æ AE ÆRØ AERØ AF  ; ..Æ : Æ AE AE Æ AE  ; ' +
            'Æ.. : Æ AE AE Æ AE ÆRØ AERØ AF Œ OE SR ß SS SS ST STRAßE STRASSE  ; <Æ :  ; ' +
            '>AE : ÆRØ AERØ AF Œ OE SR ß SS SS ST STRAßE STRASSE  ; <ß : Æ AE AE Æ AE ÆRØ AERØ AF Œ OE SR  ; ' +
            '>ss : ST STRAßE STRASSE  ; <>ß : Æ AE AE Æ AE ÆRØ AERØ AF Œ OE SR SS SS ST STRAßE STRASSE  ; ' +
            '<>Æ : ÆRØ AERØ AF Œ OE SR ß SS SS ST STRAßE STRASSE  ; ');
    end;

    [Test]
    procedure TextExpansionEquality()
    begin
        CheckExpansions(false, false,
            'order æ=ae Ae Æ=AE Ærø=AErø AF Œ=OE SR ß=ss SS st Straße=Strasse ; =ß : ß ss  ; =SS : SS  ; =ss : ß ss  ; ' +
            '=Straße : Straße Strasse  ; =Strasse : Straße Strasse  ; =Æ : Æ AE  ; =AE : Æ AE  ; =Ae : Ae  ; =æ : æ ae  ; ' +
            '=ae : æ ae  ; =Ærø : Ærø AErø  ; =AErø : Ærø AErø  ; =Œ : Œ OE  ; =OE : Œ OE  ; =st : st  ; =AF : AF  ; =SR : SR  ; ');
    end;

    [Test]
    procedure TextExpansionRanges()
    begin
        CheckExpansions(false, true,
            'ß..ß : ß ss  ; ss..ss : ß ss  ; ss..st : ß ss SS st  ; SR..ß : SR ß ss  ; ß..st : ß ss SS st  ; Æ..Æ : Æ AE  ; ' +
            'AE..AE : Æ AE  ; AE..AF : Æ AE Ærø AErø AF  ; ..Æ : æ ae Ae Æ AE  ; ' +
            'Æ.. : Æ AE Ærø AErø AF Œ OE SR ß ss SS st Straße Strasse  ; <Æ : æ ae Ae  ; ' +
            '>AE : Ærø AErø AF Œ OE SR ß ss SS st Straße Strasse  ; <ß : æ ae Ae Æ AE Ærø AErø AF Œ OE SR  ; ' +
            '>ss : SS st Straße Strasse  ; <>ß : æ ae Ae Æ AE Ærø AErø AF Œ OE SR SS st Straße Strasse  ; ' +
            '<>Æ : æ ae Ae Ærø AErø AF Œ OE SR ß ss SS st Straße Strasse  ; ');
    end;

    // Two spellings in a secondary key: the entry number decides where the key calls them equal.
    [Test]
    procedure SpellingPairsInSecondaryKey()
    var
        R: Record "FC Letter Row";
        Observer: Codeunit "Probe Observer";
        Pairs: Text;
        P: Text;
        A: Text;
        B: Text;
        Result: Text;
        ForCode: Boolean;
        I: Integer;
    begin
        Pairs := 'Straße|Strasse ; Strasse|Straße ; ß|SS ; SS|ß ; Æ|AE ; AE|Æ ; Straße1|Strasse ; Strasse1|Straße';
        foreach P in Pairs.Split(' ; ') do
            for I := 1 to 2 do begin
                ForCode := I = 1;
                A := P.Split('|').Get(1);
                B := P.Split('|').Get(2);
                R.Reset();
                R.DeleteAll();
                Add(R, ForCode, 1, A);
                Add(R, ForCode, 2, B);
                Result += A + ',' + B + ' ' + Format(I) + ' : ' + KeyOrder(R, ForCode) + ' ; ';
            end;
        Observer.Observe('order', Result);
        Observer.Expect('order',
            'Straße,Strasse 1 : STRAßE STRASSE ; Straße,Strasse 2 : Straße=Strasse ; Strasse,Straße 1 : STRAßE STRASSE ; ' +
            'Strasse,Straße 2 : Strasse=Straße ; ß,SS 1 : ß SS ; ß,SS 2 : ß SS ; SS,ß 1 : ß SS ; SS,ß 2 : ß SS ; Æ,AE 1 : Æ=AE ; ' +
            'Æ,AE 2 : Æ=AE ; AE,Æ 1 : AE=Æ ; AE,Æ 2 : AE=Æ ; Straße1,Strasse 1 : STRASSE STRAßE1 ; Straße1,Strasse 2 : Strasse Straße1 ; ' +
            'Strasse1,Straße 1 : STRAßE STRASSE1 ; Strasse1,Straße 2 : Straße Strasse1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure SpellingPairsInPrimaryKey()
    var
        CK: Record "FC Letter Code Key";
        TK: Record "FC Letter Text Key";
        Observer: Codeunit "Probe Observer";
        Pairs: Text;
        P: Text;
        A: Text;
        B: Text;
        Result: Text;
        Second: Boolean;
        GotOther: Boolean;
    begin
        Pairs := 'Straße|Strasse ; Strasse|Straße ; ß|SS ; SS|ß ; ß|ss ; Æ|AE ; AE|Æ ; Œ|OE';
        foreach P in Pairs.Split(' ; ') do begin
            A := P.Split('|').Get(1);
            B := P.Split('|').Get(2);
            CK.DeleteAll();
            CK.K := CopyStr(A, 1, 20);
            CK.Insert();
            GotOther := CK.Get(CopyStr(B, 1, 20));
            CK.K := CopyStr(B, 1, 20);
            Second := CK.Insert();
            Result += A + ',' + B + ' code get=' + Format(GotOther, 0, 9) + ' insert=' + Format(Second, 0, 9);
            TK.DeleteAll();
            TK.K := CopyStr(A, 1, 20);
            TK.Insert();
            GotOther := TK.Get(CopyStr(B, 1, 20));
            TK.K := CopyStr(B, 1, 20);
            Second := TK.Insert();
            Result += ' text get=' + Format(GotOther, 0, 9) + ' insert=' + Format(Second, 0, 9) + ' ; ';
        end;
        Observer.Observe('keys', Result);
        Observer.Expect('keys',
            'Straße,Strasse code get=false insert=true text get=true insert=false ; ' +
            'Strasse,Straße code get=false insert=true text get=true insert=false ; ' +
            'ß,SS code get=false insert=true text get=false insert=true ; SS,ß code get=false insert=true text get=false insert=true ; ' +
            'ß,ss code get=false insert=true text get=true insert=false ; Æ,AE code get=true insert=false text get=true insert=false ; ' +
            'AE,Æ code get=true insert=false text get=true insert=false ; Œ,OE code get=true insert=false text get=true insert=false ; ');
        Observer.Verify();
    end;

    [Test]
    procedure OperatorPairs()
    var
        Observer: Codeunit "Probe Observer";
        Pairs: Text;
        P: Text;
        A: Text;
        B: Text;
        CA: Code[20];
        CB: Code[20];
        Result: Text;
    begin
        Pairs := 'Á|À ; Ø|Oslo ; Ø|Ozon ; ß|ss ; ß|SS ; Æ|AE ; Æ|Z ; É|F';
        foreach P in Pairs.Split(' ; ') do begin
            A := P.Split('|').Get(1);
            B := P.Split('|').Get(2);
            CA := CopyStr(A, 1, 20);
            CB := CopyStr(B, 1, 20);
            Result += A + ',' + B + ' text<' + Format(A < B, 0, 9) + ' =' + Format(A = B, 0, 9) +
                ' code<' + Format(CA < CB, 0, 9) + ' =' + Format(CA = CB, 0, 9) + ' ; ';
        end;
        Observer.Observe('pairs', Result);
        Observer.Expect('pairs',
            'Á,À text<true =false code<true =false ; Ø,Oslo text<true =false code<true =false ; Ø,Ozon text<true =false code<true =false ; ' +
            'ß,ss text<false =false code<false =false ; ß,SS text<false =false code<false =false ; ' +
            'Æ,AE text<false =false code<false =false ; Æ,Z text<true =false code<true =false ; É,F text<true =false code<true =false ; ');
        Observer.Verify();
    end;
}
