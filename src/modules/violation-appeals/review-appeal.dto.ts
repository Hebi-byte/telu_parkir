export class ReviewAppealDto {
  status!: 'accepted' | 'rejected';
  review_note?: string;
}