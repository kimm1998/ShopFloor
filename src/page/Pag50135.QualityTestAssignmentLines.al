page 50135 "Quality Test Assignment Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "Quality Test Assignment Lines";
    Caption = 'Quality Test Assignment Lines';

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Order No."; Rec."Order No.")
                {
                    ToolTip = 'Specifies the value of the Order No. field.', Comment = '%';
                }
                field("Test Code"; Rec."Test Code")
                {
                    ToolTip = 'Specifies the value of the Test Code field.', Comment = '%';
                }
                field("Test Description"; Rec."Test Description")
                {
                    ToolTip = 'Specifies the value of the Test Description field.', Comment = '%';
                }
                field(Active; Rec.Active)
                {
                    ApplicationArea = all;
                }
                field(Mandatory; Rec.Mandatory)
                {
                    ApplicationArea = all;
                }
                field("Frequency %"; Rec."Frequency %")
                {
                    ToolTip = 'Specifies the value of the Frequency % field.', Comment = '%';
                }
            }
        }
    }
}