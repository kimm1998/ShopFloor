page 50111 "Quality Test Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "Quality Test";
    Caption = 'Quality Test';

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';
                field("Test Code"; Rec."Test Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the code for the quality test.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the quality test.';
                }
                field("Test Type"; Rec."Test Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this is a Pass/Fail or Measured test.';
                }
                field("Mandatory"; Rec."Mandatory")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this test is mandatory when assigned.';
                }
                field("Frequency %"; Rec."Frequency %")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how often this test should be performed (100% = always).';
                }
            }

            group(Measurement)
            {
                Caption = 'Measurement';
                Visible = Rec."Test Type" = Rec."Test Type"::Measured;

                field("Min Value"; Rec."Min Value")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the minimum acceptable value for measured tests.';
                }
                field("Max Value"; Rec."Max Value")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the maximum acceptable value for measured tests.';
                }
                field("Unit of Measure"; Rec."Unit of Measure")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unit of measure for measured tests.';
                }
            }

            group(Instructions)
            {
                Caption = 'Instructions';
                field("Acceptance Criteria"; Rec."Acceptance Criteria")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the acceptance criteria for this test.';
                    MultiLine = true;
                }
                field("Test Instructions"; Rec."Test Instructions")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies detailed instructions for performing this test.';
                    MultiLine = true;
                }
            }

            group(Media)
            {
                Caption = 'Media';
                field(Picture; Rec.Picture)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies a picture that illustrates this quality test.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Assignments)
            {
                ApplicationArea = All;
                Caption = 'Assignments';
                Image = Link;
                ToolTip = 'View or edit where this test should be applied.';
                RunObject = Page "Quality Test Assignment Card";
                RunPageLink = "Test Code" = field("Test Code");
            }
        }
    }
}