page 50148 "Time Sheet Active LP"
{
    PageType = CardPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "Shop Time Sheet";
    Caption = 'Time Sheet Active License Plate ';

    layout
    {
        area(Content)
        {

            field("License Plate"; Rec."License Plate")
            {
                ApplicationArea = all;
            }

        }
    }
}