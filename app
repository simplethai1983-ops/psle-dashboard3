import React, { useState, useEffect } from "react";

export default function Dashboard() {
  const dates = {
    Oral: new Date("2026-08-12"),
    Listening: new Date("2026-09-15"),
    English: new Date("2026-09-24"),
    Math: new Date("2026-09-25"),
    Chinese: new Date("2026-09-28"),
    Science: new Date("2026-09-29"),
  };

  const topicPlan = [
    "English - Comprehension",
    "Math - Fractions",
    "Science - Systems",
    "Chinese - Comprehension",
    "English - Composition",
    "Math - Word Problems",
    "Science - Energy",
  ];

  const [countdowns, setCountdowns] = useState({});
  const [studyHours, setStudyHours] = useState(0);
  const [targetHours] = useState(1.5);
  const [subjects, setSubjects] = useState({
    English: false,
    Math: false,
    Science: false,
    MotherTongue: false,
  });

  const [history, setHistory] = useState(() => {
    const saved = localStorage.getItem("studyHistory");
    return saved ? JSON.parse(saved) : [];
  });

  const [todayTopic, setTodayTopic] = useState("");
  const [timeLeft, setTimeLeft] = useState(25 * 60);
  const [isRunning, setIsRunning] = useState(false);
  const [mode, setMode] = useState("study");

  useEffect(() => {
    const interval = setInterval(() => {
      const now = new Date();
      let updated = {};
      Object.keys(dates).forEach((key) => {
        const diff = dates[key] - now;
        const days = Math.floor(diff / (1000 * 60 * 60 * 24));
        const hours = Math.floor((diff / (1000 * 60 * 60)) % 24);
        updated[key] = diff > 0 ? `${days}d ${hours}h` : "Finished";
      });
      setCountdowns(updated);
    }, 1000);

    const dayIndex = new Date().getDay();
    setTodayTopic(topicPlan[dayIndex]);
    return () => clearInterval(interval);
  }, []);

  useEffect(() => {
    localStorage.setItem("studyHistory", JSON.stringify(history));
  }, [history]);

  useEffect(() => {
    if (!isRunning) return;
    const timer = setInterval(() => {
      setTimeLeft((prev) => {
        if (prev <= 1) {
          if (mode === "study") {
            setMode("break");
            return 5 * 60;
          } else {
            setMode("study");
            return 25 * 60;
          }
        }
        return prev - 1;
      });
    }, 1000);
    return () => clearInterval(timer);
  }, [isRunning, mode]);

  const formatTime = (seconds) => {
    const m = Math.floor(seconds / 60);
    const s = seconds % 60;
    return `${m}:${s.toString().padStart(2, "0")}`;
  };

  const toggleSubject = (subj) => {
    setSubjects({ ...subjects, [subj]: !subjects[subj] });
  };

  const logToday = () => {
    const today = new Date().toLocaleDateString();
    const entry = {
      date: today,
      hours: studyHours,
      subjects: { ...subjects },
      topic: todayTopic,
    };
    setHistory([entry, ...history]);
    setStudyHours(0);
    setSubjects({ English: false, Math: false, Science: false, MotherTongue: false });
  };

  const weeklyHours = history.slice(0, 7).reduce((sum, day) => sum + day.hours, 0);
  const progress = Math.min((studyHours / targetHours) * 100, 100);

  // Custom Card Component (In-file)
  const Card = ({ children, className = "" }) => (
    <div className={`bg-white rounded-2xl shadow-md border border-gray-100 p-6 ${className}`}>
      {children}
    </div>
  );

  // Custom Button Component (In-file)
  const Button = ({ children, onClick, variant = "primary", className = "" }) => {
    const base = "px-4 py-2 rounded-lg font-medium transition-all active:scale-95 ";
    const variants = {
      primary: "bg-blue-600 text-white hover:bg-blue-700",
      outline: "border border-gray-300 text-gray-700 hover:bg-gray-50",
      destructive: "bg-red-500 text-white hover:bg-red-600",
    };
    return (
      <button onClick={onClick} className={`${base} ${variants[variant]} ${className}`}>
        {children}
      </button>
    );
  };

  return (
    <div className="max-w-2xl mx-auto p-4 space-y-6 bg-gray-50 min-h-screen">
      <Card className="text-center">
        <h1 className="text-2xl font-bold text-gray-800">📚 PSLE 2026 Countdown</h1>
        <div className="mt-4 grid grid-cols-2 gap-4 text-sm md:text-base">
          {Object.entries(countdowns).map(([key, value]) => (
            <div key={key} className="bg-blue-50 p-2 rounded-lg">
              <span className="font-semibold block text-blue-800">{key}</span>
              <span className="text-blue-600">{value}</span>
            </div>
          ))}
        </div>
      </Card>

      <Card className="bg-yellow-50 border-yellow-200 text-center">
        <h2 className="text-lg font-semibold text-yellow-800">🎯 Today’s Focus</h2>
        <p className="text-xl mt-1 font-bold text-yellow-900">{todayTopic}</p>
      </Card>

      <Card className="text-center">
        <h2 className="text-lg font-semibold mb-2">⏳ Pomodoro: {mode === "study" ? "📖 Study" : "☕ Break"}</h2>
        <p className="text-4xl font-mono font-bold text-gray-800 mb-4">{formatTime(timeLeft)}</p>
        <div className="flex justify-center gap-2">
          <Button onClick={() => setIsRunning(true)}>Start</Button>
          <Button onClick={() => setIsRunning(false)} variant="outline">Pause</Button>
          <Button onClick={() => { setIsRunning(false); setTimeLeft(25 * 60); setMode("study"); }} variant="outline">Reset</Button>
        </div>
      </Card>

      <Card>
        <h2 className="text-lg font-semibold mb-2">⏱ Daily Progress</h2>
        <div className="w-full bg-gray-200 rounded-full h-4 mb-4">
          <div className="bg-green-500 h-4 rounded-full transition-all" style={{ width: `${progress}%` }}></div>
        </div>
        <div className="flex justify-between items-center">
          <p className="text-sm font-medium">{studyHours} / {targetHours} hrs</p>
          <div className="space-x-2">
            <Button onClick={() => setStudyHours(studyHours + 0.5)} variant="outline">+30m</Button>
            <Button onClick={logToday}>✅ Log</Button>
          </div>
        </div>
      </Card>

      <Card>
        <h2 className="text-lg font-semibold mb-3">📖 Subjects Checklist</h2>
        <div className="grid grid-cols-2 gap-2">
          {Object.keys(subjects).map((subj) => (
            <Button
              key={subj}
              variant={subjects[subj] ? "primary" : "outline"}
              onClick={() => toggleSubject(subj)}
              className="text-xs md:text-sm"
            >
              {subj}
            </Button>
          ))}
        </div>
      </Card>

      <Card>
        <h2 className="text-lg font-semibold mb-2 text-gray-700">👨‍👩‍👧 Parent Logs (Last 7 Days)</h2>
        <p className="text-sm text-gray-500 mb-3">Weekly Total: <span className="font-bold text-gray-800">{weeklyHours} hrs</span></p>
        <div className="space-y-2 max-h-48 overflow-y-auto pr-2">
          {history.length === 0 && <p className="text-xs text-gray-400 italic">No logs yet.</p>}
          {history.map((entry, idx) => (
            <div key={idx} className="bg-gray-50 border p-3 rounded-xl text-xs flex justify-between items-center">
              <div>
                <span className="font-bold">{entry.date}</span>
                <p className="text-gray-500">{entry.topic}</p>
              </div>
              <span className="bg-blue-100 text-blue-700 px-2 py-1 rounded-md font-bold">{entry.hours}h</span>
            </div>
          ))}
        </div>
      </Card>
    </div>
  );
}
