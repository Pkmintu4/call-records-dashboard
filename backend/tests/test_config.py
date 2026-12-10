from app.core.config import Settings


def test_database_defaults_to_local_sqlite_without_environment() -> None:
    config = Settings(_env_file=None, database_url="")
    assert config.database_url == "sqlite:///./call_records.db"


def test_postgres_urls_are_normalized() -> None:
    config = Settings(
        _env_file=None,
        database_url="postgresql://user:password@localhost:5432/call_records",
    )
    assert config.database_url.startswith("postgresql+psycopg2://")


def test_transcription_languages_exclude_hindi_and_keep_english_telugu() -> None:
    config = Settings(
        _env_file=None,
        allowed_transcript_languages=["en", "hi", "te", "en"],
        google_speech_language_codes=["en-IN", "hi-IN", "te-IN"],
    )
    assert config.allowed_transcript_languages == ["en", "te"]
    assert config.google_speech_language_codes == ["en-IN", "te-IN"]
