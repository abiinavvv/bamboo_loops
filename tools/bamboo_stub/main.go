package main

import (
	"encoding/base64"
	"encoding/json"
	"errors"
	"io"
	"log"
	"net/http"
	"os"
	"strings"
)

const (
	port           = ":5050"
	maxRequestSize = 1 << 20 // 1 MB
	audioFile      = "audio.mp3"
)

type Request struct {
	Text string `json:"text"`
}

type Response struct {
	Transcript        string `json:"transcript"`
	LanguageCode      string `json:"language_code"`
	ReplyLanguageCode string `json:"reply_language_code"`
	QuestionEnglish   string `json:"question_english,omitempty"`
	AnswerEnglish     string `json:"answer_english,omitempty"`
	Answer            string `json:"answer"`
	AudioBase64       string `json:"audio_base64"`
	AudioMime         string `json:"audio_mime"`
}

func bambooTranscribe(w http.ResponseWriter, r *http.Request) {
	if r.Method != http.MethodPost {
		writeError(w, http.StatusMethodNotAllowed, "Only POST method is allowed")
		return
	}

	contentType := strings.ToLower(r.Header.Get("Content-Type"))
	if strings.HasPrefix(contentType, "multipart/form-data") {
		writeSpokenSample(w, r)
		return
	}

	if !strings.HasPrefix(contentType, "application/json") {
		writeError(w, http.StatusUnsupportedMediaType, "Content-Type must be application/json")
		return
	}

	r.Body = http.MaxBytesReader(w, r.Body, maxRequestSize)
	defer r.Body.Close()

	var req Request
	decoder := json.NewDecoder(r.Body)
	decoder.DisallowUnknownFields()

	if err := decoder.Decode(&req); err != nil {
		var maxErr *http.MaxBytesError
		if errors.As(err, &maxErr) {
			writeError(w, http.StatusRequestEntityTooLarge, "Request body exceeds 1 MB")
			return
		}
		writeError(w, http.StatusBadRequest, "Invalid JSON request body")
		return
	}

	if err := decoder.Decode(&struct{}{}); err != io.EOF {
		writeError(w, http.StatusBadRequest, "Request must contain only one JSON object")
		return
	}

	req.Text = strings.TrimSpace(req.Text)
	if req.Text == "" {
		writeError(w, http.StatusBadRequest, "Text field is required")
		return
	}

	audio, err := os.ReadFile(audioFile)
	if err != nil {
		log.Printf("Audio file read failed: %v", err)
		writeError(w, http.StatusInternalServerError, "Unable to read sample audio")
		return
	}

	if len(audio) < 3 || !(string(audio[:3]) == "ID3" || (audio[0] == 0xFF && audio[1]&0xE0 == 0xE0)) {
		writeError(w, http.StatusInternalServerError, "Invalid MP3 audio file")
		return
	}

	response := Response{
		Transcript:        req.Text,
		LanguageCode:      "en-IN",
		ReplyLanguageCode: "en-IN",
		QuestionEnglish:   req.Text,
		AnswerEnglish:     "This is a sample response from Bamboo AI.",
		Answer:            "This is a sample response from Bamboo AI.",
		AudioBase64:       base64.StdEncoding.EncodeToString(audio),
		AudioMime:         "audio/mpeg",
	}

	writeJSON(w, http.StatusOK, response)
}

func writeSpokenSample(w http.ResponseWriter, r *http.Request) {
	r.Body = http.MaxBytesReader(w, r.Body, 8<<20)
	defer r.Body.Close()

	if err := r.ParseMultipartForm(8 << 20); err != nil {
		writeError(w, http.StatusBadRequest, "Invalid audio upload")
		return
	}

	file, _, err := r.FormFile("audio")
	if err != nil {
		writeError(w, http.StatusBadRequest, "Audio file is required")
		return
	}
	defer file.Close()

	n, err := io.Copy(io.Discard, file)
	if err != nil || n == 0 {
		writeError(w, http.StatusBadRequest, "Audio file is required")
		return
	}

	const transcript = "This is a sample transcription."
	writeJSON(w, http.StatusOK, Response{
		Transcript:        transcript,
		LanguageCode:      "en-IN",
		ReplyLanguageCode: "en-IN",
		QuestionEnglish:   transcript,
	})
}

func writeJSON(w http.ResponseWriter, status int, data interface{}) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	if err := json.NewEncoder(w).Encode(data); err != nil {
		log.Printf("Response encoding failed: %v", err)
	}
}

func writeError(w http.ResponseWriter, status int, message string) {
	writeJSON(w, status, map[string]string{
		"error": message,
	})
}

func main() {
	http.HandleFunc("/ai/bamboo/transcribe", bambooTranscribe)

	log.Printf("Bamboo sample API running on %s", port)
	if err := http.ListenAndServe(port, nil); err != nil {
		log.Fatal(err)
	}
}
