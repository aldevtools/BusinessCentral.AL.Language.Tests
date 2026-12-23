// @expect AL0122 | Cannot implicitly convert type 'Enum Microsoft.Inventory.Item."Item Type"' to 'Enum MncEmf.Twin5050."Item Type"'.
// al-runner issue 9912: in a namespace with its own enum named like the enum of Item.Type, the field is still of its own
// enum type, so it does not convert to a variable of the file's enum in a query trigger.
// Runtime counterpart: tests/al-language/types/enum-option/EnumMemberFieldTypeItemTwin.al.
// The enum here has the field's enum's name on purpose (the MNC prefix would make it another name).
namespace MncEmf.Twin5050;

using Microsoft.Inventory.Item;

enum 55050 "Item Type"
{
    value(5; Service) { }
    value(7; OnlyTwin) { }
}

query 55050 "MNC EMF Query 5050"
{
    elements
    {
        dataitem(ItemRow; Item)
        {
            column(No; "No.") { }
        }
    }

    trigger OnBeforeOpen()
    var
        Item: Record Item;
        Twin: Enum "Item Type";
    begin
        Twin := Item.Type;
    end;
}
