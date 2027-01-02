// Permission sets whose names have letters outside ASCII, for AllObj_PermissionSet_LettersOutsideAscii in TestAllObjVirtualTable.al.
// Four names are in lower case and four in upper case. A name has at most 20 characters, so the letters are spread over the sets.
// local object: the test asserts the names of these objects.

permissionset 89951 "low àáâãäåæçèéêëìíîï"
{
    Caption = 'Letters 1';
    Assignable = true;
}

permissionset 89952 "low ðñòóôõöøùúûüýþÿß"
{
    Caption = 'Letters 2';
    Assignable = true;
}

permissionset 89953 "low œšžıłőąčęğşřůµ"
{
    Caption = 'Letters 3';
    Assignable = true;
}

permissionset 89954 "low яёжαςσωάї"
{
    Caption = 'Letters 4';
    Assignable = true;
}

permissionset 89955 "up ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏ"
{
    Caption = 'Letters 5';
    Assignable = true;
}

permissionset 89956 "up ÐÑÒÓÔÕÖØÙÚÛÜÝÞŸẞ"
{
    Caption = 'Letters 6';
    Assignable = true;
}

permissionset 89957 "up ŒŠŽİŁŐĄČĘĞŞŘŮ"
{
    Caption = 'Letters 7';
    Assignable = true;
}

permissionset 89958 "up ЯЁЖΑΣΩΆЇ"
{
    Caption = 'Letters 8';
    Assignable = true;
}
