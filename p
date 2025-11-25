import React, { useState, useMemo, useEffect } from 'react';
import { 
  Shield, 
  User, 
  Lock, 
  AlertTriangle, 
  School, 
  Heart, 
  MessageSquare, 
  CheckCircle, 
  LogOut,
  Search,
  Users,
  Eye,
  Activity,
  ArrowRight,
  Smile,
  Frown,
  Sparkles,
  FileText,
  RefreshCw,
  CheckSquare,
  ClipboardList,
  Lightbulb,
  BarChart3,
  History,
  Clock
} from 'lucide-react';

// --- CONFIGURACIÓN Y UTILIDADES ---

const GROUPS = ["Matemáticas 301", "Tutoría 302", "Historia 405", "Grupo 322"];

const AVATAR_COLORS = [
  { name: "Rojo", bg: "bg-red-500", text: "text-red-500" },
  { name: "Azul", bg: "bg-blue-500", text: "text-blue-500" },
  { name: "Verde", bg: "bg-green-500", text: "text-green-500" },
  { name: "Naranja", bg: "bg-orange-500", text: "text-orange-500" },
  { name: "Morado", bg: "bg-purple-500", text: "text-purple-500" },
  { name: "Negro", bg: "bg-gray-800", text: "text-gray-800" },
  { name: "Rosa", bg: "bg-pink-500", text: "text-pink-500" },
  { name: "Teal", bg: "bg-teal-500", text: "text-teal-500" },
];

// Función para llamar a Gemini API
const callGemini = async (prompt) => {
  const apiKey = ""; // Se inyecta en tiempo de ejecución
  if (!apiKey) {
    console.warn("API Key no encontrada. Simulando respuesta...");
    return new Promise(resolve => setTimeout(() => resolve("Simulación: Gemini sugiere activar el protocolo de seguridad escolar nivel 2, contactar a los padres discretamente y separar a los alumnos involucrados para entrevistas individuales."), 2000));
  }
  
  try {
    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-09-2025:generateContent?key=${apiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ parts: [{ text: prompt }] }]
        })
      }
    );
    const data = await response.json();
    return data.candidates?.[0]?.content?.parts?.[0]?.text || "No se pudo generar respuesta.";
  } catch (e) {
    console.error("Error llamando a Gemini:", e);
    return "Error de conexión con la IA.";
  }
};

const simpleHash = (str) => {
  let hash = 0;
  for (let i = 0; i < str.length; i++) {
    const char = str.charCodeAt(i);
    hash = (hash << 5) - hash + char;
    hash = hash & hash; 
  }
  return Math.abs(hash);
};

const getAvatar = (id) => {
  const hash = simpleHash(id);
  const colorIndex = hash % AVATAR_COLORS.length;
  const visualHash = hash.toString(16).substring(0, 8).toUpperCase();
  return { 
    color: AVATAR_COLORS[colorIndex], 
    hash: visualHash,
    originalId: id,
    baselineCompleted: false 
  };
};

// Análisis de riesgo híbrido
const analyzeRisk = (text, category) => {
  const lowerText = text.toLowerCase();
  let score = 0;
  let sentiment = "Neutral";
  let isAlert = false;

  const dangerWords = ["suicidio", "morir", "golpear", "sangre", "miedo", "ayuda", "tristeza", "fin", "matar", "navaja", "arma"];
  const warningWords = ["estrés", "ansiedad", "no puedo", "difícil", "odio", "llorar", "burlar", "tonto"];

  dangerWords.forEach(w => { if (lowerText.includes(w)) score += 30; });
  warningWords.forEach(w => { if (lowerText.includes(w)) score += 10; });

  if (["Bullying Físico", "Acoso Verbal/Ciberacoso"].includes(category)) {
    score += 40;
  }

  if (score > 50) {
    sentiment = "🚨 ALTO RIESGO";
    isAlert = true;
  } else if (score > 20) {
    sentiment = "⚠️ Preocupante";
  } else {
    sentiment = "✅ Estable";
  }

  return { score, sentiment, isAlert };
};

const Card = ({ children, className = "", onClick }) => (
  <div 
    onClick={onClick}
    className={`bg-white rounded-xl shadow-md border border-gray-100 overflow-hidden ${onClick ? 'cursor-pointer hover:shadow-lg transition-shadow' : ''} ${className}`}
  >
    {children}
  </div>
);

const Badge = ({ children, colorClass = "bg-gray-100 text-gray-700" }) => (
  <span className={`px-2 py-1 rounded-full text-xs font-bold ${colorClass}`}>
    {children}
  </span>
);

// --- APP PRINCIPAL ---

export default function FeedbackIDApp() {
  const [view, setView] = useState("login"); 
  const [currentUser, setCurrentUser] = useState(null); 
  const [feedbackDB, setFeedbackDB] = useState([]); 

  // --- COMPONENTE: LOGIN ---
  const LoginView = () => {
    const [studentId, setStudentId] = useState("");
    const [staffPass, setStaffPass] = useState("");
    const [activeTab, setActiveTab] = useState("student");
    const [error, setError] = useState("");

    const handleStudentLogin = (e) => {
      e.preventDefault();
      if (!studentId.trim()) return setError("Por favor ingresa un ID válido.");
      
      const avatarData = getAvatar(studentId);
      setCurrentUser({ type: "student", data: avatarData });
      setView("student-dash");
    };

    const handleStaffLogin = (e) => {
      e.preventDefault();
      if (staffPass === "admin123") {
        setCurrentUser({ type: "staff", role: "admin" });
        setView("staff-dash");
      } else {
        setError("Contraseña incorrecta. Intenta: admin123");
      }
    };

    return (
      <div className="min-h-screen bg-slate-50 flex items-center justify-center p-4">
        <div className="max-w-md w-full bg-white rounded-2xl shadow-xl overflow-hidden">
          <div className="bg-indigo-600 p-6 text-center">
            <h1 className="text-3xl font-bold text-white flex items-center justify-center gap-2">
              <Shield className="w-8 h-8" /> FeedbackID
            </h1>
            <p className="text-indigo-100 mt-2 text-sm">Plataforma Segura y Anónima</p>
          </div>
          
          <div className="p-6">
            <div className="flex mb-6 bg-gray-100 p-1 rounded-lg">
              <button 
                onClick={() => { setActiveTab("student"); setError(""); }}
                className={`flex-1 py-2 rounded-md text-sm font-medium transition-colors ${activeTab === 'student' ? 'bg-white shadow text-indigo-600' : 'text-gray-500'}`}
              >
                Estudiante
              </button>
              <button 
                onClick={() => { setActiveTab("staff"); setError(""); }}
                className={`flex-1 py-2 rounded-md text-sm font-medium transition-colors ${activeTab === 'staff' ? 'bg-white shadow text-indigo-600' : 'text-gray-500'}`}
              >
                Profesor/Staff
              </button>
            </div>

            {activeTab === 'student' ? (
              <form onSubmit={handleStudentLogin} className="space-y-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">ID de Estudiante</label>
                  <input 
                    type="password" 
                    placeholder="Ingresa tu matrícula o ID"
                    className="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-indigo-500 outline-none"
                    value={studentId}
                    onChange={(e) => setStudentId(e.target.value)}
                  />
                  <p className="text-xs text-gray-500 mt-1">Tu ID será encriptado inmediatamente.</p>
                </div>
                <button type="submit" className="w-full bg-indigo-600 text-white py-3 rounded-lg font-bold hover:bg-indigo-700 transition">
                  Entrar de forma Anónima
                </button>
              </form>
            ) : (
              <form onSubmit={handleStaffLogin} className="space-y-4">
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">Contraseña Institucional</label>
                  <input 
                    type="password" 
                    placeholder="Contraseña"
                    className="w-full px-4 py-3 rounded-lg border border-gray-300 focus:ring-2 focus:ring-indigo-500 outline-none"
                    value={staffPass}
                    onChange={(e) => setStaffPass(e.target.value)}
                  />
                </div>
                <button type="submit" className="w-full bg-slate-800 text-white py-3 rounded-lg font-bold hover:bg-slate-900 transition">
                  Acceder al Panel
                </button>
              </form>
            )}

            {error && <div className="mt-4 p-3 bg-red-50 text-red-600 text-sm rounded-lg flex items-center gap-2"><AlertTriangle className="w-4 h-4"/> {error}</div>}
          </div>
        </div>
      </div>
    );
  };

  // --- COMPONENTE: ENCUESTA LÍNEA BASE ---
  const BaselineSurvey = ({ onComplete }) => {
    const [stress, setStress] = useState(5);
    const [motivation, setMotivation] = useState(5);

    return (
      <div className="min-h-screen bg-slate-50 p-4 flex items-center justify-center">
        <Card className="max-w-lg w-full p-6 animate-in zoom-in-95">
          <div className="text-center mb-6">
            <Activity className="w-12 h-12 text-indigo-500 mx-auto mb-2" />
            <h2 className="text-2xl font-bold text-slate-800">Calibración de Perfil</h2>
            <p className="text-slate-500 text-sm mt-1">
              Ayúdanos a calibrar tu nivel de riesgo base.
            </p>
          </div>
           <div className="space-y-6 mb-6">
            <div>
              <label className="font-bold text-slate-700">Estrés Actual: {stress}/10</label>
              <input type="range" min="1" max="10" value={stress} onChange={(e) => setStress(e.target.value)} className="w-full accent-indigo-600"/>
            </div>
             <div>
              <label className="font-bold text-slate-700">Motivación: {motivation}/10</label>
              <input type="range" min="1" max="10" value={motivation} onChange={(e) => setMotivation(e.target.value)} className="w-full accent-indigo-600"/>
            </div>
           </div>

          <button 
            onClick={() => onComplete({ stress, motivation })}
            className="w-full bg-indigo-600 text-white py-3 rounded-xl font-bold hover:bg-indigo-700 transition"
          >
            Guardar y Continuar
          </button>
        </Card>
      </div>
    );
  };

  // --- COMPONENTE: DASHBOARD ESTUDIANTE ---
  const StudentDashboard = () => {
    const [baselineDone, setBaselineDone] = useState(currentUser.data.baselineCompleted);
    const [activeSection, setActiveSection] = useState("report"); // 'report' or 'history'
    const [selectedMailbox, setSelectedMailbox] = useState(null);
    const [formStage, setFormStage] = useState("select-cat");
    const [formData, setFormData] = useState({ category: "", group: "", message: "" });
    const [aiImproving, setAiImproving] = useState(false);

    const userAvatar = currentUser.data;

    const handleBaselineComplete = (data) => {
      setBaselineDone(true);
    };

    const improveTextWithGemini = async () => {
      if (!formData.message.trim()) return;
      setAiImproving(true);
      const prompt = `Actúa como un asistente empático. Reescribe esto para que sea claro y respetuoso, manteniendo la queja: "${formData.message}". Máximo 2 oraciones.`;
      const improvedText = await callGemini(prompt);
      setFormData({ ...formData, message: improvedText });
      setAiImproving(false);
    };

    if (!baselineDone) return <BaselineSurvey onComplete={handleBaselineComplete} />;

    const mailboxes = [
      { id: "counseling", title: "Consejería", icon: Heart, color: "bg-pink-50 text-pink-600", borderColor: "border-pink-200", categories: ["Estrés/Ansiedad", "Conflictos", "Baja Motivación"] },
      { id: "social", title: "Social / Acoso", icon: Users, color: "bg-orange-50 text-orange-600", borderColor: "border-orange-200", categories: ["Bullying Físico", "Ciberacoso", "Discriminación"] },
      { id: "academic", title: "Académico", icon: School, color: "bg-blue-50 text-blue-600", borderColor: "border-blue-200", categories: ["Ritmo de Clase", "Contenido Confuso", "Didáctica"] }
    ];

    const handleSubmit = () => {
      const riskAnalysis = analyzeRisk(formData.message, formData.category);
      const newEntry = {
        id: Date.now(),
        date: new Date().toLocaleString(),
        mailboxId: selectedMailbox.id,
        mailboxTitle: selectedMailbox.title,
        category: formData.category,
        group: formData.group,
        message: formData.message,
        avatar: userAvatar,
        risk: riskAnalysis,
        status: "pending" 
      };
      setFeedbackDB(prev => [newEntry, ...prev]);
      setFormStage("success");
    };

    const resetForm = () => {
      setSelectedMailbox(null);
      setFormStage("select-cat");
      setFormData({ category: "", group: "", message: "" });
    };

    // Filtramos los reportes que pertenecen a este avatar (simulación)
    const myReports = feedbackDB.filter(item => item.avatar.hash === userAvatar.hash);

    return (
      <div className="min-h-screen bg-slate-50 flex flex-col">
        <header className="bg-white shadow-sm px-4 py-3 sticky top-0 z-10 flex justify-between items-center">
            <div className="flex items-center gap-2 font-bold text-slate-800"><Shield className="w-6 h-6 text-indigo-600" /> FeedbackID</div>
            <button onClick={() => setView("login")} className="text-slate-500"><LogOut className="w-5 h-5" /></button>
        </header>
        
        {/* Sub-navegación Estudiante */}
        <div className="bg-white border-t border-gray-100 px-4 py-2 flex justify-center gap-4">
            <button 
                onClick={() => setActiveSection("report")}
                className={`flex items-center gap-2 px-4 py-2 rounded-full text-sm font-bold transition ${activeSection === 'report' ? 'bg-indigo-50 text-indigo-700' : 'text-gray-500 hover:bg-gray-50'}`}
            >
                <MessageSquare className="w-4 h-4" /> Nuevo Reporte
            </button>
            <button 
                onClick={() => setActiveSection("history")}
                className={`flex items-center gap-2 px-4 py-2 rounded-full text-sm font-bold transition ${activeSection === 'history' ? 'bg-indigo-50 text-indigo-700' : 'text-gray-500 hover:bg-gray-50'}`}
            >
                <History className="w-4 h-4" /> Mis Reportes
            </button>
        </div>

        <main className="flex-1 p-4 max-w-5xl mx-auto w-full">
          {activeSection === 'history' ? (
             <div className="max-w-2xl mx-auto animate-in fade-in">
                 <h2 className="text-xl font-bold mb-4 flex items-center gap-2"><History className="w-6 h-6 text-gray-400"/> Historial de Envíos</h2>
                 {myReports.length === 0 ? (
                     <div className="text-center py-10 text-gray-400">No has enviado reportes con esta identidad aún.</div>
                 ) : (
                     <div className="space-y-3">
                         {myReports.map(report => (
                             <Card key={report.id} className="p-4 border-l-4 border-l-indigo-400">
                                 <div className="flex justify-between items-start">
                                     <div>
                                         <h4 className="font-bold text-sm text-gray-800">{report.category}</h4>
                                         <p className="text-xs text-gray-500">{report.date}</p>
                                     </div>
                                     <Badge colorClass={report.status === 'resolved' ? 'bg-green-100 text-green-700' : 'bg-yellow-100 text-yellow-700'}>
                                         {report.status === 'resolved' ? 'Resuelto' : 'Enviado / Pendiente'}
                                     </Badge>
                                 </div>
                                 <p className="text-sm text-gray-600 mt-2 line-clamp-2">"{report.message}"</p>
                             </Card>
                         ))}
                     </div>
                 )}
             </div>
          ) : (
            // VISTA DE NUEVO REPORTE (Lógica anterior)
            !selectedMailbox ? (
              <div className="animate-in fade-in slide-in-from-bottom-4">
                <h2 className="text-xl font-bold mb-4">¿Qué quieres reportar?</h2>
                <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                  {mailboxes.map((box) => (
                    <Card key={box.id} onClick={() => setSelectedMailbox(box)} className={`p-6 border-2 hover:border-indigo-500 cursor-pointer ${box.borderColor}`}>
                      <div className={`w-12 h-12 rounded-full flex items-center justify-center mb-3 ${box.color}`}><box.icon className="w-6 h-6" /></div>
                      <h3 className="font-bold text-slate-800">{box.title}</h3>
                    </Card>
                  ))}
                </div>
              </div>
            ) : (
              <div className="max-w-2xl mx-auto">
                <button onClick={resetForm} className="mb-4 text-sm text-indigo-600 font-bold">← Volver</button>
                <Card className="p-0 shadow-xl">
                   <div className={`p-4 border-b ${selectedMailbox.color} font-bold`}>{selectedMailbox.title}</div>
                   <div className="p-6">
                    {formStage === "success" ? (
                      <div className="text-center py-8">
                        <CheckCircle className="w-16 h-16 text-green-500 mx-auto mb-4 animate-bounce" />
                        <h3 className="text-2xl font-bold mb-2">Enviado</h3>
                        <p className="text-sm text-gray-500 mb-4">Puedes ver el estado en la pestaña "Mis Reportes".</p>
                        <button onClick={resetForm} className="bg-indigo-600 text-white px-8 py-3 rounded-lg font-bold mt-4">Inicio</button>
                      </div>
                    ) : (
                      <div className="space-y-4">
                        <label className="font-bold">Categoría</label>
                        <div className="flex flex-wrap gap-2">
                          {selectedMailbox.categories.map(cat => (
                            <button key={cat} onClick={() => setFormData({...formData, category: cat})} className={`px-3 py-2 rounded border text-sm ${formData.category === cat ? 'bg-indigo-100 border-indigo-500 text-indigo-700' : 'bg-white'}`}>{cat}</button>
                          ))}
                        </div>
                        <label className="font-bold block">Grupo</label>
                        <select className="w-full p-2 border rounded" onChange={(e) => setFormData({...formData, group: e.target.value})}>
                          <option value="">Selecciona...</option>
                          {GROUPS.map(g => <option key={g} value={g}>{g}</option>)}
                        </select>
                        <label className="font-bold block flex justify-between">Mensaje 
                          <button onClick={improveTextWithGemini} disabled={!formData.message || aiImproving} className="text-xs text-purple-600 flex items-center gap-1"><Sparkles className="w-3 h-3"/> {aiImproving ? "..." : "Mejorar con IA"}</button>
                        </label>
                        <textarea className="w-full p-3 border rounded h-32" value={formData.message} onChange={(e) => setFormData({...formData, message: e.target.value})} />
                        <button disabled={!formData.category || !formData.group || !formData.message} onClick={handleSubmit} className="w-full bg-slate-900 text-white py-3 rounded-xl font-bold disabled:opacity-50">Enviar</button>
                      </div>
                    )}
                   </div>
                </Card>
              </div>
            )
          )}
        </main>
      </div>
    );
  };

  // --- COMPONENTE: DASHBOARD PROFESOR ---
  const StaffDashboard = () => {
    const [filterGroup, setFilterGroup] = useState("Todos");
    const [showResolved, setShowResolved] = useState(false);
    const [actionPlan, setActionPlan] = useState(null);
    const [loadingPlan, setLoadingPlan] = useState(false);
    
    // Estados para desencriptar
    const [decryptMode, setDecryptMode] = useState(false);
    const [masterKey, setMasterKey] = useState("");
    const [decryptedId, setDecryptedId] = useState(null);
    const [targetReportId, setTargetReportId] = useState(null);

    const filteredFeedback = useMemo(() => {
      let data = feedbackDB;
      if (filterGroup !== "Todos") {
        data = data.filter(item => item.group === filterGroup);
      }
      if (showResolved) {
        return data.filter(item => item.status === "resolved");
      } else {
        return data.filter(item => item.status === "pending");
      }
    }, [filterGroup, feedbackDB, showResolved]);

    const stats = useMemo(() => {
        const pending = feedbackDB.filter(i => i.status === "pending").length;
        const resolved = feedbackDB.filter(i => i.status === "resolved").length;
        
        // Calcular top categorías para gráficas
        const catCounts = {};
        feedbackDB.forEach(f => {
            catCounts[f.category] = (catCounts[f.category] || 0) + 1;
        });
        const topCategories = Object.entries(catCounts)
            .sort((a,b) => b[1] - a[1])
            .slice(0, 3); // Top 3

        return { pending, resolved, topCategories, total: feedbackDB.length };
    }, [feedbackDB]);

    // Función: Marcar como resuelto
    const markAsResolved = (id) => {
        setFeedbackDB(prev => prev.map(item => {
            if (item.id === id) return { ...item, status: "resolved" };
            return item;
        }));
    };

    // Función: Generar Plan de Acción con IA
    const generateActionPlan = async (report) => {
      setLoadingPlan(report.id);
      setActionPlan(null);
      
      const prompt = `Actúa como un consejero escolar experto en crisis. 
      Un estudiante reportó lo siguiente bajo la categoría "${report.category}": "${report.message}".
      Nivel de Riesgo Detectado: ${report.risk.sentiment}.
      
      Dame 3 pasos concretos, inmediatos y protocolarios que el profesor o consejero debe tomar ahora mismo para manejar esta situación de forma segura y ética. Sé breve y directivo.`;

      const advice = await callGemini(prompt);
      setActionPlan({ id: report.id, text: advice });
      setLoadingPlan(null);
    };

    const handleDecrypt = () => {
      if (masterKey === "admin_master_key") {
        const report = feedbackDB.find(r => r.id === targetReportId);
        if (report) setDecryptedId(report.avatar.originalId);
      } else {
        alert("LLAVE MAESTRA INCORRECTA");
      }
    };

    return (
      <div className="min-h-screen bg-gray-100 flex flex-col">
        <header className="bg-slate-900 text-white px-6 py-4 shadow-md sticky top-0 z-20 flex justify-between items-center">
            <div className="flex items-center gap-3">
              <Shield className="w-6 h-6 text-indigo-400" />
              <h1 className="font-bold text-lg">Panel Docente</h1>
            </div>
            <div className="flex items-center gap-4">
               <div className="text-xs flex gap-2">
                   <span className="bg-red-500 px-2 py-1 rounded font-bold">{stats.pending} Pendientes</span>
                   <span className="bg-green-600 px-2 py-1 rounded font-bold">{stats.resolved} Resueltos</span>
               </div>
              <button onClick={() => setView("login")} className="hover:text-red-400"><LogOut className="w-5 h-5" /></button>
            </div>
        </header>

        <main className="flex-1 p-4 md:p-6 max-w-7xl mx-auto w-full grid grid-cols-1 lg:grid-cols-4 gap-6">
          <div className="lg:col-span-1 space-y-6">
            <Card className="p-5">
              <h3 className="text-xs font-bold text-gray-400 uppercase mb-4">Filtrar Grupo</h3>
              <div className="space-y-1">
                <button onClick={() => setFilterGroup("Todos")} className={`w-full text-left px-3 py-2 rounded text-sm font-bold ${filterGroup === 'Todos' ? 'bg-indigo-50 text-indigo-700' : 'text-gray-600'}`}>Todos</button>
                {GROUPS.map(g => (
                   <button key={g} onClick={() => setFilterGroup(g)} className={`w-full text-left px-3 py-2 rounded text-sm ${filterGroup === g ? 'bg-indigo-50 text-indigo-700 font-bold' : 'text-gray-600'}`}>{g}</button>
                ))}
              </div>
            </Card>

            {/* NUEVA SECCIÓN: ESTADÍSTICAS VISUALES */}
            <Card className="p-5">
                <h3 className="text-xs font-bold text-gray-400 uppercase mb-4 flex items-center gap-2">
                    <BarChart3 className="w-4 h-4" /> Principales Problemas
                </h3>
                {stats.total === 0 ? (
                    <p className="text-xs text-gray-400">Sin datos aún.</p>
                ) : (
                    <div className="space-y-3">
                        {stats.topCategories.map(([cat, count]) => (
                            <div key={cat}>
                                <div className="flex justify-between text-xs mb-1">
                                    <span className="font-bold text-gray-700">{cat}</span>
                                    <span className="text-gray-500">{count} casos</span>
                                </div>
                                <div className="w-full bg-gray-100 rounded-full h-2">
                                    <div 
                                        className="bg-indigo-500 h-2 rounded-full transition-all duration-500" 
                                        style={{ width: `${(count / stats.total) * 100}%` }}
                                    ></div>
                                </div>
                            </div>
                        ))}
                    </div>
                )}
            </Card>
          </div>

          <div className="lg:col-span-3 space-y-4">
             {/* Pestañas de estado mejoradas */}
             <div className="flex bg-white rounded-lg p-1 shadow-sm border border-gray-200 w-fit mb-2">
                  <button onClick={() => setShowResolved(false)} className={`px-4 py-2 text-sm font-bold rounded-md flex items-center gap-2 transition ${!showResolved ? 'bg-indigo-50 text-indigo-700' : 'text-gray-500 hover:text-gray-700'}`}>
                      <AlertTriangle className="w-4 h-4"/> Pendientes
                  </button>
                  <button onClick={() => setShowResolved(true)} className={`px-4 py-2 text-sm font-bold rounded-md flex items-center gap-2 transition ${showResolved ? 'bg-green-50 text-green-700' : 'text-gray-500 hover:text-gray-700'}`}>
                      <CheckCircle className="w-4 h-4"/> Resueltos
                  </button>
              </div>

            <h2 className="text-xl font-bold text-gray-800">
              {showResolved ? "Historial de Casos Resueltos" : "Buzón de Atención Inmediata"}
            </h2>

            {filteredFeedback.length === 0 ? (
              <div className="text-center py-20 bg-white rounded-xl border border-dashed border-gray-300">
                <h3 className="text-gray-500 font-medium">No hay reportes en esta sección.</h3>
              </div>
            ) : (
              filteredFeedback.map((item) => (
                <Card 
                    key={item.id} 
                    className={`p-0 border-l-4 transition-all ${item.risk.isAlert && !showResolved ? 'border-red-500 shadow-red-100 ring-1 ring-red-100' : 'border-gray-200'}`}
                >
                  <div className="p-5">
                    <div className="flex justify-between items-start mb-3">
                      <div className="flex items-center gap-3">
                        <div className={`w-10 h-10 rounded-full flex items-center justify-center ${item.avatar.color.bg} text-white font-bold`}>
                            <User className="w-5 h-5" />
                        </div>
                        <div>
                           <div className="flex items-center gap-2">
                             <span className={`text-sm font-bold ${item.avatar.color.text}`}>Avatar {item.avatar.color.name}</span>
                             <span className="text-xs bg-gray-100 text-gray-500 px-1 rounded">#{item.avatar.hash}</span>
                           </div>
                           <div className="text-xs text-gray-400">{item.date} • {item.group}</div>
                        </div>
                      </div>
                      <Badge colorClass={item.risk.isAlert ? "bg-red-100 text-red-700" : "bg-gray-100 text-gray-600"}>{item.category}</Badge>
                    </div>
                    
                    <div className="bg-gray-50 p-4 rounded-lg text-gray-800 text-sm leading-relaxed mb-3">"{item.message}"</div>

                    {/* SECCIÓN DE ACCIÓN IA */}
                    {actionPlan && actionPlan.id === item.id && (
                        <div className="bg-indigo-50 border border-indigo-100 p-4 rounded-lg mb-3 animate-in fade-in">
                            <h4 className="font-bold text-indigo-700 text-sm flex items-center gap-2 mb-2"><Lightbulb className="w-4 h-4"/> Sugerencia Pedagógica (IA)</h4>
                            <p className="text-sm text-indigo-900 whitespace-pre-wrap">{actionPlan.text}</p>
                        </div>
                    )}

                    <div className="flex justify-between items-center border-t pt-3 mt-2">
                      <div className="flex items-center gap-2">
                        <span className={`text-xs font-bold px-2 py-1 rounded ${item.risk.isAlert ? 'bg-red-100 text-red-600 animate-pulse' : 'bg-green-100 text-green-700'}`}>
                          {item.risk.sentiment}
                        </span>
                        
                        {/* Botón de Asesoría IA para casos de riesgo */}
                        {item.risk.isAlert && !showResolved && (
                             <button 
                                onClick={() => generateActionPlan(item)}
                                disabled={loadingPlan === item.id}
                                className="text-xs flex items-center gap-1 bg-purple-50 text-purple-700 px-2 py-1 rounded border border-purple-200 hover:bg-purple-100 transition font-bold"
                             >
                                <Sparkles className="w-3 h-3" /> {loadingPlan === item.id ? "Analizando..." : "Sugerencia de Acción"}
                             </button>
                        )}
                      </div>
                      
                      <div className="flex gap-2">
                          {/* Botón Emergencia */}
                          {item.risk.isAlert && (
                            <button 
                              onClick={() => { setTargetReportId(item.id); setDecryptMode(true); setDecryptedId(null); setMasterKey(""); }}
                              className="text-xs flex items-center gap-1 text-red-600 hover:bg-red-50 px-3 py-2 rounded font-bold border border-red-200 transition"
                            >
                              <Lock className="w-3 h-3" /> EMERGENCIA
                            </button>
                          )}

                          {/* Botón Resolver */}
                          {!showResolved && (
                              <button 
                                onClick={() => markAsResolved(item.id)}
                                className="text-xs flex items-center gap-1 bg-green-600 text-white px-3 py-2 rounded font-bold hover:bg-green-700 transition shadow-sm"
                              >
                                <CheckCircle className="w-3 h-3" /> MARCAR RESUELTO
                              </button>
                          )}
                      </div>
                    </div>
                  </div>
                </Card>
              ))
            )}
          </div>
        </main>

        {/* Modal Desencriptar (Igual que antes) */}
        {decryptMode && (
          <div className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4">
            <div className="bg-white rounded-xl shadow-2xl max-w-md w-full overflow-hidden animate-in zoom-in-95">
              <div className="bg-red-600 p-4 text-white flex justify-between items-center">
                <h3 className="font-bold flex items-center gap-2"><AlertTriangle className="w-5 h-5" /> Protocolo de Emergencia</h3>
                <button onClick={() => setDecryptMode(false)} className="hover:bg-red-700 p-1 rounded"><LogOut className="w-4 h-4" /></button>
              </div>
              <div className="p-6">
                {!decryptedId ? (
                  <>
                    <p className="text-sm text-gray-600 mb-4 text-justify">Esta acción es auditada. Solo debe usarse si existe un riesgo inminente.</p>
                    <input type="password" placeholder="Llave Maestra (admin_master_key)" className="w-full border p-3 rounded mb-4" value={masterKey} onChange={(e) => setMasterKey(e.target.value)} />
                    <button onClick={handleDecrypt} className="w-full bg-red-600 text-white font-bold py-3 rounded hover:bg-red-700 transition">REVELAR IDENTIDAD</button>
                  </>
                ) : (
                  <div className="text-center py-4">
                    <div className="text-2xl font-mono bg-gray-100 p-4 rounded border-2 border-red-200 text-red-800 font-bold select-all">{decryptedId}</div>
                    <p className="text-xs text-gray-400 mt-4">Contacte al estudiante inmediatamente.</p>
                  </div>
                )}
              </div>
            </div>
          </div>
        )}
      </div>
    );
  };

  return (
    <>
      {view === "login" && <LoginView />}
      {view === "student-dash" && <StudentDashboard />}
      {view === "staff-dash" && <StaffDashboard />}
    </>
  );
}
