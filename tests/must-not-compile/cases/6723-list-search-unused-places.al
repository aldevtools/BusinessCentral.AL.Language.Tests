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
// A List search called as a statement in every place a statement can stand (al-runner issue 12930), `asserterror` included.
table 53926 "MNC LSU Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
}
codeunit 53926 "MNC LSU Places"
{
    procedure P()
    var
        L: List of [Integer];
        Rec: Record "MNC LSU Row";
        I: Integer;
        B: Boolean;
    begin
        L.Contains(1);
        L.IndexOf(1);
        L.LastIndexOf(1);
        begin L.Contains(1); end;
        begin L.IndexOf(1); end;
        begin L.LastIndexOf(1); end;
        if B then L.Contains(1);
        if B then L.IndexOf(1);
        if B then L.LastIndexOf(1);
        if B then I := 1 else L.Contains(1);
        if B then I := 1 else L.IndexOf(1);
        if B then I := 1 else L.LastIndexOf(1);
        if B then begin L.Contains(1); end;
        if B then begin L.IndexOf(1); end;
        if B then begin L.LastIndexOf(1); end;
        for I := 1 to 2 do L.Contains(1);
        for I := 1 to 2 do L.IndexOf(1);
        for I := 1 to 2 do L.LastIndexOf(1);
        for I := 2 downto 1 do L.Contains(1);
        for I := 2 downto 1 do L.IndexOf(1);
        for I := 2 downto 1 do L.LastIndexOf(1);
        foreach I in L do L.Contains(1);
        foreach I in L do L.IndexOf(1);
        foreach I in L do L.LastIndexOf(1);
        while B do L.Contains(1);
        while B do L.IndexOf(1);
        while B do L.LastIndexOf(1);
        repeat L.Contains(1); until B;
        repeat L.IndexOf(1); until B;
        repeat L.LastIndexOf(1); until B;
        case I of 1: L.Contains(1); end;
        case I of 1: L.IndexOf(1); end;
        case I of 1: L.LastIndexOf(1); end;
        case I of 1: I := 2; else L.Contains(1); end;
        case I of 1: I := 2; else L.IndexOf(1); end;
        case I of 1: I := 2; else L.LastIndexOf(1); end;
        with Rec do L.Contains(1);
        with Rec do L.IndexOf(1);
        with Rec do L.LastIndexOf(1);
        asserterror L.Contains(1);
        asserterror L.IndexOf(1);
        asserterror L.LastIndexOf(1);
        asserterror begin L.Contains(1); end;
        asserterror begin L.IndexOf(1); end;
        asserterror begin L.LastIndexOf(1); end;
    end;
}
