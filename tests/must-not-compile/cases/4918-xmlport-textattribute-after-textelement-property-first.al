// @expect AL0335 | Attributes must be specified before elements inside of an element.
// The control of 4657 (al-runner issue 10375): the same members with MinOccurs first, where the root text element takes it: AL0335 at the text attribute after the text element, as in master case 2253.
// The compilers of BC 27, 28 and 29 (AL 16.4 on BC 27, AL 17.0 on BC 28, AL 18.0 on BC 29) give the same.
xmlport 51939 "MNC LP4918 X"
{
    schema
    {
        textelement(Root)
        {
            MinOccurs = Zero;
            tableelement(Row; Integer)
            {
            }
            textelement(A)
            {
            }
            textattribute(B)
            {
            }
        }
    }
}
