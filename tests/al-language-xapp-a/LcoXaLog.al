// Log of the lookup-close-only probe (tests/al-language/pages/lookup-close-only/): the extensions of Customer and of the page "Customer Lookup"
// in cross-app fixtures B, C and D write here, the test codeunit "LKC Lookup Close Tests" of the main test app reads and clears it. No other test uses it.
codeunit 54305 "XA LCO Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Clear()
    begin
        Entries := '';
    end;
}
