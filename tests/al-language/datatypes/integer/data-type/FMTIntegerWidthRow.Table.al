// local object: the CaptionClass on the Integer and Format in its validation trigger are the inputs under test.
table 96392 "FMT Integer Width Row"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Number; Integer)
        {
            CaptionClass = '3,Width';

            trigger OnValidate()
            begin
                Rec.Displayed := Format(Rec.Number, 3, 0);
            end;
        }
        field(3; Displayed; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
