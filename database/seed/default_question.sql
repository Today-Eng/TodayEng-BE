-- Gemini 호출 실패 시 사용하는 기본 질문
-- interest_tag 참조가 필요하므로 애플리케이션 최초 기동 후 실행

-- 관심사 26종 등록 전이면 ERROR 1242로 중단
SELECT IF(
    (SELECT COUNT(*) FROM interest_tag) >= 26,
    'interest_tag ready',
    (SELECT 1 UNION ALL SELECT 2)
) AS precheck;

INSERT IGNORE INTO default_question (
    question_code,
    question_type,
    interest_tag_id,
    question_text,
    korean_translation,
    is_active,
    created_at,
    updated_at
)
SELECT
    q.question_code,
    'MAIN',
    it.interest_tag_id,
    q.question_text,
    q.korean_translation,
    TRUE,
    NOW(),
    NOW()
FROM (
    SELECT 'CULTURE_BOOK' AS tag_name,
           'MAIN_CULTURE_BOOK_01' AS question_code,
           'Did you read anything interesting today?' AS question_text,
           '오늘 흥미롭게 읽은 것이 있었나요?' AS korean_translation
    UNION ALL SELECT 'CULTURE_BOOK', 'MAIN_CULTURE_BOOK_02',
           'Was there a book or story you thought about today?',
           '오늘 생각난 책이나 이야기가 있었나요?'
    UNION ALL SELECT 'CULTURE_BOOK', 'MAIN_CULTURE_BOOK_03',
           'Is there anything you would like to read these days?',
           '요즘 읽어보고 싶은 것이 있나요?'

    UNION ALL SELECT 'MOVIE', 'MAIN_MOVIE_01',
           'Did you watch or think about any movies today?',
           '오늘 보거나 생각난 영화가 있었나요?'
    UNION ALL SELECT 'MOVIE', 'MAIN_MOVIE_02',
           'Is there a movie you would like to watch these days?',
           '요즘 보고 싶은 영화가 있나요?'
    UNION ALL SELECT 'MOVIE', 'MAIN_MOVIE_03',
           'What kind of movie would match your mood today?',
           '오늘 기분에는 어떤 영화가 잘 어울릴 것 같나요?'

    UNION ALL SELECT 'ART_DESIGN', 'MAIN_ART_DESIGN_01',
           'Did you see any interesting art or design today?',
           '오늘 흥미로운 미술이나 디자인을 보았나요?'
    UNION ALL SELECT 'ART_DESIGN', 'MAIN_ART_DESIGN_02',
           'Was there a color or design that caught your attention today?',
           '오늘 눈길을 끈 색이나 디자인이 있었나요?'
    UNION ALL SELECT 'ART_DESIGN', 'MAIN_ART_DESIGN_03',
           'Is there anything creative you would like to make?',
           '직접 만들어보고 싶은 창작물이 있나요?'

    UNION ALL SELECT 'PERFORMANCE_EXHIBITION', 'MAIN_PERFORMANCE_EXHIBITION_01',
           'Did you see or hear about an interesting performance or exhibition today?',
           '오늘 흥미로운 공연이나 전시에 대해 보거나 들은 것이 있나요?'
    UNION ALL SELECT 'PERFORMANCE_EXHIBITION', 'MAIN_PERFORMANCE_EXHIBITION_02',
           'Is there a performance or exhibition you would like to visit?',
           '가보고 싶은 공연이나 전시가 있나요?'
    UNION ALL SELECT 'PERFORMANCE_EXHIBITION', 'MAIN_PERFORMANCE_EXHIBITION_03',
           'What kind of performance or exhibition do you enjoy most?',
           '어떤 종류의 공연이나 전시를 가장 좋아하나요?'

    UNION ALL SELECT 'MUSIC', 'MAIN_MUSIC_01',
           'Did you listen to any music you enjoyed today?',
           '오늘 즐겁게 들은 음악이 있었나요?'
    UNION ALL SELECT 'MUSIC', 'MAIN_MUSIC_02',
           'Was there a song that matched your mood today?',
           '오늘 기분과 잘 어울리는 노래가 있었나요?'
    UNION ALL SELECT 'MUSIC', 'MAIN_MUSIC_03',
           'Is there a song or artist you have been enjoying lately?',
           '요즘 자주 듣는 노래나 좋아하는 아티스트가 있나요?'

    UNION ALL SELECT 'DRAMA', 'MAIN_DRAMA_01',
           'Did you watch or think about any dramas today?',
           '오늘 보거나 생각난 드라마가 있었나요?'
    UNION ALL SELECT 'DRAMA', 'MAIN_DRAMA_02',
           'Is there a drama you have been enjoying lately?',
           '요즘 재미있게 보고 있는 드라마가 있나요?'
    UNION ALL SELECT 'DRAMA', 'MAIN_DRAMA_03',
           'Was there a drama character or scene that stayed with you?',
           '기억에 남는 드라마 속 인물이나 장면이 있나요?'

    UNION ALL SELECT 'CELEBRITY', 'MAIN_CELEBRITY_01',
           'Did you see any interesting news about a celebrity today?',
           '오늘 연예인과 관련해 흥미롭게 본 소식이 있었나요?'
    UNION ALL SELECT 'CELEBRITY', 'MAIN_CELEBRITY_02',
           'Is there a celebrity you have been interested in lately?',
           '요즘 관심 있게 보고 있는 연예인이 있나요?'
    UNION ALL SELECT 'CELEBRITY', 'MAIN_CELEBRITY_03',
           'What do you like about your favorite celebrity?',
           '좋아하는 연예인의 어떤 점이 마음에 드나요?'

    UNION ALL SELECT 'CARTOON_ANIMATION', 'MAIN_CARTOON_ANIMATION_01',
           'Did you watch or read any cartoons or animation today?',
           '오늘 만화나 애니메이션을 보았나요?'
    UNION ALL SELECT 'CARTOON_ANIMATION', 'MAIN_CARTOON_ANIMATION_02',
           'Is there a cartoon or animation you have been enjoying lately?',
           '요즘 재미있게 보고 있는 만화나 애니메이션이 있나요?'
    UNION ALL SELECT 'CARTOON_ANIMATION', 'MAIN_CARTOON_ANIMATION_03',
           'Is there a character you especially like?',
           '특별히 좋아하는 캐릭터가 있나요?'

    UNION ALL SELECT 'BROADCAST', 'MAIN_BROADCAST_01',
           'Did you watch anything interesting today?',
           '오늘 재미있게 본 방송이나 영상이 있었나요?'
    UNION ALL SELECT 'BROADCAST', 'MAIN_BROADCAST_02',
           'Is there a show you have been enjoying lately?',
           '요즘 즐겨 보는 프로그램이 있나요?'
    UNION ALL SELECT 'BROADCAST', 'MAIN_BROADCAST_03',
           'Was there anything you watched recently that stayed with you?',
           '최근 본 것 중 기억에 남는 것이 있었나요?'
) q
JOIN interest_tag it
    ON it.tag_name = q.tag_name;

INSERT IGNORE INTO default_question (
    question_code,
    question_type,
    interest_tag_id,
    question_text,
    korean_translation,
    is_active,
    created_at,
    updated_at
)
SELECT
    q.question_code,
    'MAIN',
    it.interest_tag_id,
    q.question_text,
    q.korean_translation,
    TRUE,
    NOW(),
    NOW()
FROM (
    SELECT 'DAILY_THOUGHT' AS tag_name,
           'MAIN_DAILY_THOUGHT_01' AS question_code,
           'What was the most memorable part of your day?' AS question_text,
           '오늘 가장 기억에 남는 순간은 무엇이었나요?' AS korean_translation
    UNION ALL SELECT 'DAILY_THOUGHT', 'MAIN_DAILY_THOUGHT_02',
           'Was there anything that made you feel good today?',
           '오늘 기분 좋게 만든 일이 있었나요?'
    UNION ALL SELECT 'DAILY_THOUGHT', 'MAIN_DAILY_THOUGHT_03',
           'What did you think about the most today?',
           '오늘 가장 많이 생각한 것은 무엇인가요?'

    UNION ALL SELECT 'PARENTING_MARRIAGE', 'MAIN_PARENTING_MARRIAGE_01',
           'Did you have a memorable moment with your family today?',
           '오늘 가족과 함께한 기억에 남는 순간이 있었나요?'
    UNION ALL SELECT 'PARENTING_MARRIAGE', 'MAIN_PARENTING_MARRIAGE_02',
           'Was there anything that made you appreciate your family today?',
           '오늘 가족에게 고마움을 느낀 일이 있었나요?'
    UNION ALL SELECT 'PARENTING_MARRIAGE', 'MAIN_PARENTING_MARRIAGE_03',
           'Is there something you would like to do with your family soon?',
           '가까운 시일 내에 가족과 함께 하고 싶은 일이 있나요?'

    UNION ALL SELECT 'PET', 'MAIN_PET_01',
           'Did your pet do anything memorable today?',
           '오늘 반려동물이 기억에 남는 행동을 했나요?'
    UNION ALL SELECT 'PET', 'MAIN_PET_02',
           'What do you enjoy most about spending time with your pet?',
           '반려동물과 함께할 때 가장 좋은 점은 무엇인가요?'
    UNION ALL SELECT 'PET', 'MAIN_PET_03',
           'Is there something you would like to do with your pet soon?',
           '조만간 반려동물과 함께 하고 싶은 일이 있나요?'

    UNION ALL SELECT 'GOOD_WRITING_IMAGE', 'MAIN_GOOD_WRITING_IMAGE_01',
           'Did you see any words or images that inspired you today?',
           '오늘 마음에 와닿은 글이나 이미지가 있었나요?'
    UNION ALL SELECT 'GOOD_WRITING_IMAGE', 'MAIN_GOOD_WRITING_IMAGE_02',
           'Was there a phrase that stayed in your mind today?',
           '오늘 마음속에 남은 문장이 있었나요?'
    UNION ALL SELECT 'GOOD_WRITING_IMAGE', 'MAIN_GOOD_WRITING_IMAGE_03',
           'What kind of words or images comfort you?',
           '어떤 글이나 이미지가 당신에게 위로가 되나요?'

    UNION ALL SELECT 'FASHION_BEAUTY', 'MAIN_FASHION_BEAUTY_01',
           'Did you wear or see something you liked today?',
           '오늘 마음에 드는 옷이나 스타일을 입거나 보았나요?'
    UNION ALL SELECT 'FASHION_BEAUTY', 'MAIN_FASHION_BEAUTY_02',
           'Was there a style that caught your attention today?',
           '오늘 눈길을 끈 스타일이 있었나요?'
    UNION ALL SELECT 'FASHION_BEAUTY', 'MAIN_FASHION_BEAUTY_03',
           'Is there a style you would like to try?',
           '새롭게 시도해보고 싶은 스타일이 있나요?'

    UNION ALL SELECT 'INTERIOR_DIY', 'MAIN_INTERIOR_DIY_01',
           'Did you change or organize anything in your space today?',
           '오늘 주변 공간을 바꾸거나 정리한 것이 있나요?'
    UNION ALL SELECT 'INTERIOR_DIY', 'MAIN_INTERIOR_DIY_02',
           'Is there anything you would like to change about your space?',
           '현재 공간에서 바꾸고 싶은 부분이 있나요?'
    UNION ALL SELECT 'INTERIOR_DIY', 'MAIN_INTERIOR_DIY_03',
           'What kind of space makes you feel comfortable?',
           '어떤 공간에서 가장 편안함을 느끼나요?'

    UNION ALL SELECT 'GARDENING', 'MAIN_GARDENING_01',
           'Did you spend any time with plants today?',
           '오늘 식물과 함께 시간을 보냈나요?'
    UNION ALL SELECT 'GARDENING', 'MAIN_GARDENING_02',
           'Is there a plant you have been interested in lately?',
           '요즘 관심 있는 식물이 있나요?'
    UNION ALL SELECT 'GARDENING', 'MAIN_GARDENING_03',
           'What do you enjoy about taking care of plants?',
           '식물을 돌볼 때 어떤 점이 좋나요?'

    UNION ALL SELECT 'PRODUCT_REVIEW', 'MAIN_PRODUCT_REVIEW_01',
           'Did you use or discover a useful product today?',
           '오늘 사용하거나 발견한 유용한 제품이 있었나요?'
    UNION ALL SELECT 'PRODUCT_REVIEW', 'MAIN_PRODUCT_REVIEW_02',
           'Did anything you bought recently meet your expectations?',
           '최근 구매한 것 중 기대에 잘 맞았던 제품이 있나요?'
    UNION ALL SELECT 'PRODUCT_REVIEW', 'MAIN_PRODUCT_REVIEW_03',
           'Is there something you are thinking about buying these days?',
           '요즘 구매를 고민하고 있는 것이 있나요?'

    UNION ALL SELECT 'COOKING_RECIPE', 'MAIN_COOKING_RECIPE_01',
           'Did you eat or make anything you enjoyed today?',
           '오늘 맛있게 먹거나 직접 만든 음식이 있었나요?'
    UNION ALL SELECT 'COOKING_RECIPE', 'MAIN_COOKING_RECIPE_02',
           'Is there a dish you would like to cook soon?',
           '조만간 직접 만들어보고 싶은 음식이 있나요?'
    UNION ALL SELECT 'COOKING_RECIPE', 'MAIN_COOKING_RECIPE_03',
           'What food would match your mood today?',
           '오늘 기분에는 어떤 음식이 잘 어울릴 것 같나요?'
) q
JOIN interest_tag it
    ON it.tag_name = q.tag_name;

INSERT IGNORE INTO default_question (
    question_code,
    question_type,
    interest_tag_id,
    question_text,
    korean_translation,
    is_active,
    created_at,
    updated_at
)
SELECT
    q.question_code,
    'MAIN',
    it.interest_tag_id,
    q.question_text,
    q.korean_translation,
    TRUE,
    NOW(),
    NOW()
FROM (
    SELECT 'GAME' AS tag_name,
           'MAIN_GAME_01' AS question_code,
           'Did you play or think about any games today?' AS question_text,
           '오늘 게임을 하거나 게임에 대해 생각한 적이 있나요?' AS korean_translation
    UNION ALL SELECT 'GAME', 'MAIN_GAME_02',
           'Was there a memorable moment from a game you played recently?',
           '최근 한 게임에서 기억에 남는 순간이 있었나요?'
    UNION ALL SELECT 'GAME', 'MAIN_GAME_03',
           'Is there a game you would like to play these days?',
           '요즘 해보고 싶은 게임이 있나요?'

    UNION ALL SELECT 'SPORTS', 'MAIN_SPORTS_01',
           'Did you play or watch any sports today?',
           '오늘 운동을 하거나 스포츠 경기를 보았나요?'
    UNION ALL SELECT 'SPORTS', 'MAIN_SPORTS_02',
           'Was there a sports moment that impressed you recently?',
           '최근 인상 깊었던 스포츠 장면이 있었나요?'
    UNION ALL SELECT 'SPORTS', 'MAIN_SPORTS_03',
           'Is there a sport you would like to try or practice more?',
           '새롭게 해보거나 더 연습하고 싶은 운동이 있나요?'

    UNION ALL SELECT 'PHOTOGRAPHY', 'MAIN_PHOTOGRAPHY_01',
           'Did you take or see a photo you liked today?',
           '오늘 마음에 드는 사진을 찍거나 보았나요?'
    UNION ALL SELECT 'PHOTOGRAPHY', 'MAIN_PHOTOGRAPHY_02',
           'Was there a moment you wanted to capture in a photo today?',
           '오늘 사진으로 남기고 싶었던 순간이 있었나요?'
    UNION ALL SELECT 'PHOTOGRAPHY', 'MAIN_PHOTOGRAPHY_03',
           'What kind of things do you enjoy taking pictures of?',
           '어떤 것을 사진으로 찍는 것을 좋아하나요?'

    UNION ALL SELECT 'CAR', 'MAIN_CAR_01',
           'Did you see or hear about an interesting car today?',
           '오늘 흥미로운 자동차를 보거나 관련 이야기를 들었나요?'
    UNION ALL SELECT 'CAR', 'MAIN_CAR_02',
           'Is there a car you have been interested in lately?',
           '요즘 관심 있게 보고 있는 자동차가 있나요?'
    UNION ALL SELECT 'CAR', 'MAIN_CAR_03',
           'Where would you like to go on a drive?',
           '드라이브를 간다면 어디로 가고 싶나요?'

    UNION ALL SELECT 'HOBBY', 'MAIN_HOBBY_01',
           'Did you spend time on a hobby today?',
           '오늘 취미 활동을 하며 시간을 보냈나요?'
    UNION ALL SELECT 'HOBBY', 'MAIN_HOBBY_02',
           'What hobby have you been enjoying lately?',
           '요즘 즐기고 있는 취미는 무엇인가요?'
    UNION ALL SELECT 'HOBBY', 'MAIN_HOBBY_03',
           'Is there a new hobby you would like to try?',
           '새롭게 시작해보고 싶은 취미가 있나요?'

    UNION ALL SELECT 'DOMESTIC_TRAVEL', 'MAIN_DOMESTIC_TRAVEL_01',
           'Did you visit or think about any interesting places today?',
           '오늘 흥미로운 장소를 방문하거나 떠올린 적이 있나요?'
    UNION ALL SELECT 'DOMESTIC_TRAVEL', 'MAIN_DOMESTIC_TRAVEL_02',
           'Is there a place in Korea you would like to visit soon?',
           '조만간 가보고 싶은 국내 여행지가 있나요?'
    UNION ALL SELECT 'DOMESTIC_TRAVEL', 'MAIN_DOMESTIC_TRAVEL_03',
           'What is a memorable place you have visited in Korea?',
           '국내에서 가본 곳 중 기억에 남는 장소는 어디인가요?'

    UNION ALL SELECT 'INTERNATIONAL_TRAVEL', 'MAIN_INTERNATIONAL_TRAVEL_01',
           'Did anything make you think about traveling abroad today?',
           '오늘 해외여행을 떠올리게 한 것이 있었나요?'
    UNION ALL SELECT 'INTERNATIONAL_TRAVEL', 'MAIN_INTERNATIONAL_TRAVEL_02',
           'Which country or city would you like to visit someday?',
           '언젠가 가보고 싶은 나라나 도시는 어디인가요?'
    UNION ALL SELECT 'INTERNATIONAL_TRAVEL', 'MAIN_INTERNATIONAL_TRAVEL_03',
           'Is there a place abroad that you are curious about?',
           '궁금하거나 관심 있는 해외 여행지가 있나요?'

    UNION ALL SELECT 'RESTAURANT', 'MAIN_RESTAURANT_01',
           'Did you eat anything especially good today?',
           '오늘 특별히 맛있게 먹은 음식이 있었나요?'
    UNION ALL SELECT 'RESTAURANT', 'MAIN_RESTAURANT_02',
           'Did you discover or hear about a restaurant you want to visit?',
           '가보고 싶은 맛집을 발견하거나 알게 되었나요?'
    UNION ALL SELECT 'RESTAURANT', 'MAIN_RESTAURANT_03',
           'What kind of food are you craving these days?',
           '요즘 어떤 음식이 가장 먹고 싶나요?'
) q
JOIN interest_tag it
    ON it.tag_name = q.tag_name;

INSERT IGNORE INTO default_question (
    question_code,
    question_type,
    interest_tag_id,
    question_text,
    korean_translation,
    is_active,
    created_at,
    updated_at
)
VALUES
(
    'FOLLOW_UP_01',
    'FOLLOW_UP',
    NULL,
    'Can you tell me a little more about that?',
    '그것에 대해 조금 더 자세히 이야기해 주실래요?',
    TRUE,
    NOW(),
    NOW()
),
(
    'FOLLOW_UP_02',
    'FOLLOW_UP',
    NULL,
    'How did you feel about that?',
    '그때 어떤 기분이 들었나요?',
    TRUE,
    NOW(),
    NOW()
),
(
    'FOLLOW_UP_03',
    'FOLLOW_UP',
    NULL,
    'What made that memorable for you?',
    '그것이 기억에 남은 이유는 무엇인가요?',
    TRUE,
    NOW(),
    NOW()
),
(
    'FOLLOW_UP_04',
    'FOLLOW_UP',
    NULL,
    'What stood out to you most about it?',
    '그중 가장 인상 깊었던 점은 무엇인가요?',
    TRUE,
    NOW(),
    NOW()
),
(
    'FOLLOW_UP_05',
    'FOLLOW_UP',
    NULL,
    'Was there anything surprising about it?',
    '그중 놀랍거나 예상 밖이었던 점이 있었나요?',
    TRUE,
    NOW(),
    NOW()
),
(
    'FOLLOW_UP_06',
    'FOLLOW_UP',
    NULL,
    'How would you describe that experience?',
    '그 경험을 어떻게 표현하고 싶나요?',
    TRUE,
    NOW(),
    NOW()
),
(
    'FOLLOW_UP_07',
    'FOLLOW_UP',
    NULL,
    'What would you like to do next?',
    '다음에는 무엇을 해보고 싶나요?',
    TRUE,
    NOW(),
    NOW()
),
(
    'FOLLOW_UP_08',
    'FOLLOW_UP',
    NULL,
    'Would you do anything differently next time?',
    '다음에는 다르게 해보고 싶은 것이 있나요?',
    TRUE,
    NOW(),
    NOW()
);
