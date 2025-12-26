module Analytics
  class ContentQualityCalculator
    MAX_SCORE = 100

    def self.call(input)
      new(input).call
    end

    def initialize(input)
      # {
      #   rating_avg: Float | nil,
      #   rating_count: Integer | nil,
      #   title_length: Integer | nil,
      #   image_count: Integer | nil,
      #   bullet_count: Integer | nil,
      #   description_length: Integer | nil
      # }
      @rating_avg = input[:rating_avg]
      @rating_count = input[:rating_count]
      @title_length = input[:title_length]
      @image_count = input[:image_count]
      @bullet_count = input[:bullet_count]
      @description_length = input[:description_length]
    end

    def call
      score =
        rating_score +
        content_score +
        confidence_score

      [[score.round, 0].max, MAX_SCORE].min
    end

    private

    def rating_score
      return 0 unless @rating_avg

      # 1.0 → 0 pts, 5.0 → 30 pts
      ((@rating_avg - 1.0) / 4.0 * 30).clamp(0, 30)
    end

    def content_score
      title_pts +
        image_pts +
        bullet_pts +
        description_pts
    end

    def confidence_score
      return 0 unless @rating_count

      # Saturates after ~500 reviews
      capped = [@rating_count, 500].min
      (Math.log10(capped + 1) / Math.log10(501)) * 30
    end

    # ---- CONTENT SUB-SCORES ----

    def title_pts
      return 0 unless @title_length

      # Ideal: 50–150 chars
      [[@title_length / 150.0 * 10, 10].min, 0].max
    end

    def image_pts
      return 0 unless @image_count

      # Ideal: 5+ images
      [[@image_count / 5.0 * 10, 10].min, 0].max
    end

    def bullet_pts
      return 0 unless @bullet_count

      # Ideal: 5 bullets
      [[@bullet_count / 5.0 * 10, 10].min, 0].max
    end

    def description_pts
      return 0 unless @description_length

      # Ideal: 300+ chars
      [[@description_length / 300.0 * 10, 10].min, 0].max
    end
  end
end
