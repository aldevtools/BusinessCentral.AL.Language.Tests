// @expect AL0162 | 'OnRun' is not a valid trigger for this object type. Check the object documentation for supported triggers.
// OnRun in an xmlport (an xmlport has OnInitXmlPort, OnPreXmlPort and OnPostXmlPort).
xmlport 57706 "MNC Run Xmlport"
{
    schema { textelement(Root) { } }
    trigger OnRun()
    begin
    end;
}
